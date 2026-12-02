#!/usr/bin/env node
// Emit the Playwright handle API from scripts/surface.mjs and scripts/options.mjs.
//
// Writes:
//   Model/options.generated.mbt
//   Playwright/types.generated.mbt
//   Playwright/encode.generated.mbt
//   Playwright/ffi.generated.mbt
//   Playwright/<module>.generated.mbt
//
// Usage: node scripts/gen-playwright.mjs [--check]
import { spawnSync } from "node:child_process"
import { lstatSync, mkdirSync, readFileSync, readlinkSync, rmSync, symlinkSync, unlinkSync, writeFileSync } from "node:fs"
import { homedir } from "node:os"
import { dirname, join, relative } from "node:path"
import { enumTypes, optionTypes } from "./options.mjs"
import { groups, handles } from "./surface.mjs"

const root = join(import.meta.dirname, "..")
const check = process.argv.includes("--check")
const outDir = join(root, "Playwright")
const modelDir = join(root, "Model")

const formatMbt = (text) => {
  const r = spawnSync("moonfmt", ["-"], {
    input: text,
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
    env: {
      ...process.env,
      PATH: `${homedir()}/.moon/bin:${process.env.PATH ?? ""}`,
    },
  })
  if (r.status !== 0) {
    console.error("gen-playwright: moonfmt failed\n" + r.stdout + r.stderr)
    process.exit(1)
  }
  return r.stdout.endsWith("\n") ? r.stdout : r.stdout + "\n"
}

const write = (path, text) => {
  if (path.endsWith(".mbt")) text = formatMbt(text)
  const prev = (() => {
    try {
      return readFileSync(path, "utf8")
    } catch {
      return null
    }
  })()
  if (prev === text) return false
  if (check) {
    console.error("gen-playwright: " + path + " is stale")
    process.exit(1)
  }
  const relOut = relative(root, path)
  const genPath = join(root, "generated", relOut)
  mkdirSync(dirname(genPath), { recursive: true })
  writeFileSync(genPath, text)
  const relTarget = relative(dirname(path), genPath)
  let okLink = false
  try {
    const st = lstatSync(path)
    if (st.isSymbolicLink() && readlinkSync(path) === relTarget) okLink = true
    else unlinkSync(path)
  } catch {}
  if (!okLink) symlinkSync(relTarget, path)
  return true
}

const snake = (s) => s.replace(/([a-z0-9])([A-Z])/g, "$1_$2").toLowerCase()

const structs = new Map(Object.entries(optionTypes).map(([name, info]) => [name, info.fields]))
const enums = enumTypes

const classify = (type) => {
  const optional = type.endsWith("?")
  const inner = optional ? type.slice(0, -1).trim() : type
  if (inner.startsWith("FixedArray[")) {
    const elem = inner.slice("FixedArray[".length, -1).trim()
    return { kind: "array", optional, inner, elem, elemInfo: classify(elem) }
  }
  if (inner === "Bytes") return { kind: "bytes", optional, inner }
  if (inner === "Map[String, String]") return { kind: "strmap", optional, inner }
  if (structs.has(inner)) return { kind: "struct", optional, inner }
  if (enums.has(inner)) return { kind: "enum", optional, inner }
  if (["String", "Int", "Double", "Bool"].includes(inner)) return { kind: "prim", optional, inner }
  throw new Error("unknown field type " + type)
}

const mbtString = (s) => JSON.stringify(s)

const encodeFn = (name) => "encode_" + snake(name)

const encodeFiles = []
const externs = []
let externN = 0

const fresh = (prefix) => `${prefix}_${externN++}`

function emitEncode(name, fields) {
  const params = []
  const args = []
  const assigns = []
  fields.forEach((field, i) => {
    const info = classify(field.type)
    const p = "a" + i
    params.push(p)
    const key = field.key
    if (!info.optional) {
      assigns.push(`  o[${mbtString(key)}] = ${p}`)
    } else {
      assigns.push(`  if (${p} !== undefined) o[${mbtString(key)}] = ${p}`)
    }
    if (info.kind === "prim" && !info.optional) {
      args.push(`@ffi.js(v.${field.name})`)
    } else if (info.kind === "bytes" && !info.optional) {
      args.push(`@ffi.bytes_to_buffer(v.${field.name})`)
    } else if (info.kind === "strmap" && !info.optional) {
      args.push(`@ffi.string_map_to_js(v.${field.name})`)
    } else if (info.kind === "array" && !info.optional && info.elemInfo.kind === "struct") {
      args.push(`@ffi.js(v.${field.name}.map(fn(x) { ${encodeFn(info.elemInfo.inner)}(x) }))`)
    } else if (info.kind === "struct" && !info.optional) {
      args.push(`${encodeFn(info.inner)}(v.${field.name})`)
    } else if (info.kind === "enum" && !info.optional) {
      args.push(`@ffi.js(@Model.${info.inner}::wire(v.${field.name}))`)
    } else if (info.kind === "bytes") {
      args.push(
        `match v.${field.name} {\n      Some(x) => @ffi.bytes_to_buffer(x)\n      None => @ffi.ffi_undefined()\n    }`,
      )
    } else if (info.kind === "strmap") {
      args.push(
        `match v.${field.name} {\n      Some(x) => @ffi.string_map_to_js(x)\n      None => @ffi.ffi_undefined()\n    }`,
      )
    } else if (info.kind === "array" && info.elemInfo.kind === "struct") {
      args.push(
        `match v.${field.name} {\n      Some(x) => @ffi.js(x.map(fn(item) { ${encodeFn(info.elemInfo.inner)}(item) }))\n      None => @ffi.ffi_undefined()\n    }`,
      )
    } else if (info.kind === "struct") {
      args.push(
        `match v.${field.name} {\n      Some(x) => ${encodeFn(info.inner)}(x)\n      None => @ffi.ffi_undefined()\n    }`,
      )
    } else if (info.kind === "enum") {
      args.push(
        `match v.${field.name} {\n      Some(x) => @ffi.js(@Model.${info.inner}::wire(x))\n      None => @ffi.ffi_undefined()\n    }`,
      )
    } else {
      args.push(
        `match v.${field.name} {\n      Some(x) => @ffi.js(x)\n      None => @ffi.ffi_undefined()\n    }`,
      )
    }
  })
  const ext = fresh("ffi_obj")
  const jsParams = fields.map((_, i) => "a" + i).join(", ")
  externs.push(
    `extern "js" fn ${ext}(${params.map((p) => p + " : @ffi.Js").join(", ")}) -> @ffi.Js =\n  #| (${jsParams}) => {\n  #|   const o = {}\n${assigns.map((a) => "  #|   " + a.trim()).join("\n")}\n  #|   return o\n  #| }`,
  )
  encodeFiles.push(
    `///|\nfn ${encodeFn(name)}(v : @Model.${name}) -> @ffi.Js {\n  ${ext}(\n    ${args.join(",\n    ")},\n  )\n}`,
  )
}

for (const [name, fields] of structs) emitEncode(name, fields)

const items = groups.flatMap(([, list]) => list)
const byKey = new Map()
for (const item of items) {
  const key = (item.recv ?? "") + "." + (item.name ?? item.fn)
  byKey.set(key, item)
}

const argInfo = (arg) => classify(arg.optional ? arg.type + "?" : arg.type)

function externFor(item) {
  const args = item.args ?? []
  const params = []
  if (item.recv) params.push("recv : " + item.recv)
  const jsNames = []
  if (item.recv) jsNames.push("self")
  for (const arg of args) {
    const info = argInfo(arg)
    const ty = info.kind === "prim" && !info.optional ? info.inner : "@ffi.Js"
    params.push(arg.name + " : " + ty)
    jsNames.push(arg.name)
  }
  const ext = fresh("ffi")
  let body
  const head = `(${jsNames.join(", ")}) => `
  if (item.get) body = head + `self.${item.get}`
  else if (item.event) body = head + `self.waitForEvent(${mbtString(item.event)})`
  else if (item.eval) body = head + `self.evaluate(source).then((v) => JSON.stringify(v === undefined ? null : v))`
  else if (item.waitFn) body = head + `self.${item.js}(expression, undefined, options).then(() => undefined)`
  else if (item.module) body = null
  else {
    const callArgs = (item.args ?? []).map((a) => a.name).join(", ")
    let call = `self.${item.js}(${callArgs})`
    if (item.sync && item.ret === "Int") call = `(${call}) | 0`
    if (!item.sync && item.ret === "Int") call = `(${call}).then((n) => n | 0)`
    body = head + call
  }
  if (item.module) {
    return null
  } else {
    const retTy =
      item.sync && !item.retNull && item.ret !== "Unit" && !item.retArray && item.ret !== "Bytes" && item.ret !== "Map[String, String]"
        ? mbtRet(item)
        : "@ffi.Js"
    externs.push(`extern "js" fn ${ext}(${params.join(", ")}) -> ${retTy} =\n  #| ${body}`)
  }
  return ext
}

function mbtRet(item) {
  if (item.ret === "Unit") return "Unit"
  if (item.retNull) return item.ret + "?"
  return item.ret
}

function effectRet(item) {
  return `@Effect.Effect[${mbtRet(item)}, @Errors.PlaywrightError, R]`
}

function passArg(arg) {
  const info = argInfo(arg)
  if (info.kind === "prim" && !info.optional) return arg.name
  if (info.kind === "bytes" && !info.optional) return `@ffi.bytes_to_buffer(${arg.name})`
  if (info.kind === "strmap" && !info.optional) return `@ffi.string_map_to_js(${arg.name})`
  if (info.kind === "array" && !info.optional && info.elemInfo.kind === "struct") {
    return `@ffi.js(${arg.name}.map(fn(item) { ${encodeFn(info.elemInfo.inner)}(item) }))`
  }
  if (info.kind === "array" && !info.optional) return `@ffi.js(${arg.name})`
  if (info.kind === "struct" && !info.optional) return `${encodeFn(info.inner)}(${arg.name})`
  if (info.kind === "enum" && !info.optional) return `@ffi.js(@Model.${info.inner}::wire(${arg.name}))`
  if (info.kind === "bytes") {
    return `match ${arg.name} {\n      Some(x) => @ffi.bytes_to_buffer(x)\n      None => @ffi.ffi_undefined()\n    }`
  }
  if (info.kind === "strmap") {
    return `match ${arg.name} {\n      Some(x) => @ffi.string_map_to_js(x)\n      None => @ffi.ffi_undefined()\n    }`
  }
  if (info.kind === "array" && info.elemInfo.kind === "struct") {
    return `match ${arg.name} {\n      Some(x) => @ffi.js(x.map(fn(item) { ${encodeFn(info.elemInfo.inner)}(item) }))\n      None => @ffi.ffi_undefined()\n    }`
  }
  if (info.kind === "struct") {
    return `match ${arg.name} {\n      Some(x) => ${encodeFn(info.inner)}(x)\n      None => @ffi.ffi_undefined()\n    }`
  }
  if (info.kind === "enum") {
    return `match ${arg.name} {\n      Some(x) => @ffi.js(@Model.${info.inner}::wire(x))\n      None => @ffi.ffi_undefined()\n    }`
  }
  return `match ${arg.name} {\n      Some(x) => @ffi.js(x)\n      None => @ffi.ffi_undefined()\n    }`
}

function sigArgs(item, extraBound) {
  const args = item.args ?? []
  const bits = []
  if (item.recv && !item.fn) bits.push("self : " + item.recv)
  for (const arg of args) {
    const info = argInfo(arg)
    const ty = argMbtType(info)
    if (arg.optional) bits.push(`${arg.name}? : ${ty}`)
    else bits.push(`${arg.name} : ${ty}`)
  }
  const bound = extraBound ? `R : ${extraBound}` : "R"
  const params = [`[${bound}]`, item.recv && !item.fn ? item.recv + "::" + item.name : item.name]
  return { bits, params }
}

function argMbtType(info) {
  if (info.kind === "struct" || info.kind === "enum") return `@Model.${info.inner}`
  if (info.kind === "array" && (info.elemInfo.kind === "struct" || info.elemInfo.kind === "enum")) {
    return `FixedArray[@Model.${info.elemInfo.inner}]`
  }
  return info.inner
}

function callInner(item, ext) {
  const args = item.args ?? []
  const actual = []
  if (item.recv) actual.push("self")
  for (const arg of args) actual.push(passArg(arg))
  return `${ext}(${actual.join(", ")})`
}

function wrapAsync(item, call) {
  const lifted = `let raw : @Effect.Effect[@ffi.Js, @Errors.PlaywrightError, R] = lift(fn() { ${call} })`
  if (item.ret === "Unit") return `{\n    ${lifted}\n    raw.as_unit()\n  }`
  if (item.ret === "Bytes") return `{\n    ${lifted}\n    raw.map(fn(v) { @ffi.bytes_from_js(v) })\n  }`
  if (item.ret === "Map[String, String]") return `{\n    ${lifted}\n    raw.map(fn(v) { @ffi.js_to_string_map(v) })\n  }`
  if (item.retArray) {
    return `{\n    ${lifted}\n    raw.map(fn(v) { Array::from_fixed_array(@ffi.js_array_to_fixed(v).map(fn(x) { x.cast() })) })\n  }`
  }
  if (item.retNull || item.ret === "String" || item.ret === "Bool" || item.ret === "Int") {
    const body = item.retNull
      ? `if @ffi.is_null(v) {\n        None\n      } else {\n        Some(v.cast())\n      }`
      : `v.cast()`
    return `{\n    ${lifted}\n    raw.map(fn(v) { ${body} })\n  }`
  }
  return `lift(fn() { ${call} })`
}

function emitItem(item, extOf) {
  if (item.scopeOf) return emitScoped(item)
  const ext = extOf.get(item)
  const doc = docOf(item)
  if (item.fn) {
    return `${doc}pub fn ${item.fn}() -> ${item.ret} {\n  load_engine(${mbtString(item.export)})\n}`
  }
  const args = (item.args ?? []).length
    ? "\n  " + ["self : " + item.recv, ...(item.args ?? []).map(fmtArg)].join(",\n  ") + ",\n"
    : "self : " + item.recv
  const name = `${item.recv}::${item.name}`
  if (item.sync && item.retArray) {
    const ret = mbtRet(item)
    const call = callInner(item, ext)
    return `${doc}pub fn ${name}(${args}) -> ${ret} {\n  Array::from_fixed_array(@ffi.js_array_to_fixed(${call}).map(fn(v) { v.cast() }))\n}`
  }
  if (item.sync && !item.retNull) {
    const ret = mbtRet(item)
    const call = callInner(item, ext)
    return `${doc}pub fn ${name}(${args}) -> ${ret} {\n  ${call}\n}`
  }
  if (item.sync && item.retNull) {
    const call = callInner(item, ext)
    return `${doc}pub fn ${name}(${args}) -> ${mbtRet(item)} {\n  let raw = ${call}\n  if @ffi.is_null(raw) {\n    None\n  } else {\n    Some(raw.cast())\n  }\n}`
  }
  const bound = "R"
  const argList = ["self : " + item.recv, ...(item.args ?? []).map(fmtArg)]
  return `${doc}pub fn[${bound}] ${name}(\n  ${argList.join(",\n  ")},\n) -> ${effectRet(item)} {\n  ${wrapAsync(item, callInner(item, ext))}\n}`
}

function fmtArg(arg) {
  const info = argInfo(arg)
  const ty = argMbtType(info)
  return arg.optional ? `${arg.name}? : ${ty}` : `${arg.name} : ${ty}`
}

function docOf(item) {
  const up = item.upstream ? `\n///\n/// - **Upstream**: \`playwright-core\` \`${item.upstream}\`` : ""
  return `///|\n/// ${item.doc}${up}\n`
}

function emitScoped(item) {
  const base = byKey.get((item.recv ?? "") + "." + item.scopeOf)
  if (!base) throw new Error("missing scope target " + item.scopeOf)
  const argList = ["self : " + item.recv, ...(base.args ?? []).map(fmtArg)]
  const required = (base.args ?? []).filter((a) => !a.optional)
  const optional = (base.args ?? []).filter((a) => a.optional)
  const reqPass = required.map((a) => a.name).join(", ")
  const prefix = reqPass ? reqPass + ", " : ""
  let opened
  if (optional.length === 0) {
    opened = `self.${base.name}(${reqPass})`
  } else if (optional.length === 1) {
    const o = optional[0]
    opened = `match ${o.name} {\n      Some(value) => self.${base.name}(${prefix}${o.name}=value)\n      None => self.${base.name}(${reqPass})\n    }`
  } else {
    throw new Error(item.name + " scopes a method with more than one optional argument")
  }
  const doc = docOf(item)
  return `${doc}pub fn[R : @Effect.HasScope] ${item.recv}::${item.name}(\n  ${argList.join(",\n  ")},\n) -> @Effect.Effect[${base.ret}, @Errors.PlaywrightError, R] {\n  let opened = ${opened}\n  @Effect.acquire_release(opened, fn(value) { value.close().ignore() })\n}`
}

// externs first so ids are stable in the method files
const extOf = new Map()
for (const item of items) {
  if (!item.scopeOf) extOf.set(item, externFor(item))
}

const header = (file) =>
  `// Generated by scripts/gen-playwright.mjs (${file}). Do not edit.\n`

const typeFile =
  header("handles") +
  "\n" +
  handles
    .map(
      (name) =>
        `///|\n/// \`playwright-core\` ${name}. The value is the JavaScript object.\n#external\npub type ${name}\n`,
    )
    .join("\n")

const ffiFile =
  header("ffi") +
  `
///|
#module("effect/Effect")
extern "js" fn ffi_try_promise(thunk : (@ffi.Js) -> @ffi.Js) -> @ffi.Js = "tryPromise"

///|
extern "js" fn ffi_cause_name(error : @ffi.Js) -> String =
  #| (error) => {
  #|   const cause = error && error.cause !== undefined ? error.cause : error
  #|   return cause && typeof cause.name === "string" ? cause.name : "Error"
  #| }

///|
extern "js" fn ffi_cause_message(error : @ffi.Js) -> String =
  #| (error) => {
  #|   const cause = error && error.cause !== undefined ? error.cause : error
  #|   if (cause && typeof cause.message === "string" && cause.message.length > 0) return cause.message
  #|   return String(cause)
  #| }

///|
/// chromium / firefox / webkit are values. A #module import is always called,
/// so it cannot bind them. createRequire from node:module is legal in Moon's
/// CommonJS test output and in the ESM bundle, under Node and under Bun.
#module("node:module")
extern "js" fn ffi_create_require(filename : String) -> @ffi.Js = "createRequire"

///|
extern "js" fn ffi_argv_file() -> String =
  #| () => process.argv[1]

///|
extern "js" fn ffi_load_playwright(require_from : @ffi.Js) -> @ffi.Js =
  #| (requireFrom) => requireFrom("playwright-core")

///|
extern "js" fn ffi_engine_export(loaded : @ffi.Js, name : String) -> BrowserType =
  #| (loaded, name) => loaded[name]

///|
fn load_engine(name : String) -> BrowserType {
  ffi_engine_export(ffi_load_playwright(ffi_create_require(ffi_argv_file())), name)
}

///|
fn[A, R] lift(thunk : () -> @ffi.Js) -> @Effect.Effect[A, @Errors.PlaywrightError, R] {
  let raw : @Effect.Effect[A, @ffi.Js, R] = @Effect.unsafe_from_js(
    ffi_try_promise(fn(_) { thunk() }),
  )
  raw.map_error(fn(error) {
    @Errors.PlaywrightError::from_name(ffi_cause_name(error), ffi_cause_message(error))
  })
}

` +
  externs.join("\n\n") +
  "\n"

const encodeFile = header("encoders") + "\n" + encodeFiles.join("\n\n") + "\n"

function mbtFieldType(info) {
  if (info.kind === "array") return info.inner
  return info.inner
}

const optionChunks = [...structs.entries()].map(([name, fields]) => {
  const doc = optionTypes[name].doc
  const body = fields.map((field) => `  ${field.name} : ${field.type}`).join("\n")
  const params = fields.map((field) => {
    const info = classify(field.type)
    const ty = mbtFieldType(info)
    return info.optional ? `${field.name}? : ${ty}` : `${field.name} : ${ty}`
  })
  const names = fields.map((field) => field.name).join(", ")
  return `///|\n/// ${doc}\npub(all) struct ${name} {\n${body}\n}\n\n///|\n/// Build \`${name}\`. An omitted field is \`None\`.\npub fn ${name}::make(\n  ${params.join(",\n  ")},\n) -> ${name} {\n  ${name}::{ ${names}, }\n}`
})
const optionFile = header("options") + "\n" + optionChunks.join("\n\n") + "\n"

let changed = 0
const emit = (name, text) => {
  if (write(join(outDir, name), text)) {
    changed++
    console.log("wrote " + name)
  }
}
rmSync(join(modelDir, "builders.generated.mbt"), { force: true })
rmSync(join(modelDir, "options.mbt"), { force: true })
if (write(join(modelDir, "options.generated.mbt"), optionFile)) {
  changed++
  console.log("wrote Model/options.generated.mbt")
}
emit("types.generated.mbt", typeFile)
emit("ffi.generated.mbt", ffiFile)
emit("encode.generated.mbt", encodeFile)
for (const [file, list] of groups) {
  const body = list.map((item) => emitItem(item, extOf)).join("\n\n")
  emit(file + ".generated.mbt", header(file) + "\n" + body + "\n")
}
console.log("gen-playwright: " + (changed === 0 ? "up to date" : changed + " files"))
