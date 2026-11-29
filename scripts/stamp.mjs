// 给单文件落地页的图标 URL 补内容哈希（md5 前 8 位）。
// 页面没有构建步骤：改完图标跑一次 `node scripts/stamp.mjs`，或在部署前跑（CI 里一行）。
import { createHash } from 'node:crypto'
import { readFileSync, writeFileSync } from 'node:fs'

const files = ['favicon.ico', 'icons/icon.svg', 'apple-touch-icon.png', 'apps/calorie/icons/icon.svg', 'apps/expense/icons/icon.svg']
const version = Object.fromEntries(
  files.map((f) => [f, createHash('md5').update(readFileSync(f)).digest('hex').slice(0, 8)]),
)

const path = 'index.html'
const re = /(?:\/apps\/(?:calorie|expense))?\/?(?:favicon\.ico|apple-touch-icon\.png|icons\/icon\.svg)(?:\?v=[0-9a-f]+)?/g
const html = readFileSync(path, 'utf8').replace(re, (m) => {
  const clean = m.replace(/\?v=[0-9a-f]+$/, '').replace(/^\//, '')
  return `/${clean}?v=${version[clean]}`
})
writeFileSync(path, html)
console.log('stamped', Object.keys(version).length, 'icons')
