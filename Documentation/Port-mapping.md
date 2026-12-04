# Port mapping — 現場写真管理 App (Claris sample 0123) → 4D 21.2

Source: `現場写真管理 App.fmp12` (株式会社データファーム, published by Claris
International Inc. at https://content.claris.com/jpapps/0123). The `.fmp12`
itself is **not** part of this repository (`/Source/` is gitignored); this
port was built from data extracted with `fmptools` (github.com/evanmiller/fmptools,
MIT, v0.2.3 / fd32a6c).

## Schema mapping

| FileMaker table | 4D dataclass | Notes |
|---|---|---|
| 現場 | `Sites` | 主キー → `fmId` (verbatim UUID) + longint `id` autosequence PK |
| 撮影写真 | `Photos` | 現場_serial (UUID FK) → longint `siteID` resolved through `Sites.fmId`; original UUID kept in `siteFmRef` |
| setting | `AppSettings` | audit columns only in the source |

Why the UUID→longint dance: on 4D 21.2 a Text/Alpha primary key fails data-file
creation (`Wrong field type`), and a relation with an Alpha UUID endpoint is
**silently dropped** by the catalog importer (ORDA traversal then returns Null
with no dialog and no log). The port therefore uses longint keys everywhere and
keeps the FileMaker UUIDs as plain (non-unique, non-key) Text columns.

Field mapping (現場):

| FileMaker field | 4D field | Type |
|---|---|---|
| 主キー | `fmId` | Text (provenance) |
| 現場名 | `name` | Text |
| 郵便番号 | `postalCode` | Text |
| 住所 | `address` | Text |
| 建物 | `building` | Text |
| 備考 | `note` | Text |
| 画像 | `picture` | Picture (empty for all rows in the source) |
| 作成日 | `createdDate` | Date |
| 作成情報タイムスタンプ / 作成者 / 修正情報タイムスタンプ / 修正者 | `createdStamp` / `createdBy` / `updatedStamp` / `updatedBy` | Text, verbatim |

Field mapping (撮影写真):

| FileMaker field | 4D field | Type |
|---|---|---|
| 主キー | `fmId` | Text (provenance) |
| 現場_serial | `siteID` (+ `siteFmRef`) | Longint FK (+ Text provenance) |
| 番号 | `number` | Longint (1, 2, empty in the source) |
| 通し番号 | `serialNumber` | Text (empty calc in the source) |
| 写真タイトル | `photoTitle` | Text |
| 次の写真タイトル | `nextPhotoTitle` | Text (empty calc in the source) |
| 写真 | `photo` | Picture |
| 備考 | `note` | Text |
| audit ×4 | `createdStamp` / `createdBy` / `updatedStamp` / `updatedBy` | Text, verbatim |

FileMaker calculations (unstored, empty in the fmp2sqlite dump):

| Calculation | Port implementation |
|---|---|
| 現場.撮影枚数 | `Sites_reload` / `SiteDetail_refresh`: `$site.photos.length` |
| 現場.最終撮影日 | latest related photo's 作成情報タイムスタンプ, date part |
| 撮影写真.通し番号 / 次の写真タイトル | left empty (empty in the source too) |

## Data mapping

Two sites, three photos, one settings row — identical to the source file.
The photo list timestamps visible in the Claris product screenshot
(2023/06/26 10:14:12, 2023/06/13 19:48:36, 2023/06/09 8:48:54) match the
seeded `createdStamp` values.

### Container pictures

The fmp12 stores three container pictures. Stock `fmp2json`/`fmp2sqlite`
(v0.2.3) abort on this file (chunk code 0x25, below), and container **binary
content** is not exported by fmptools anyway — the `container` columns only
carry tokens ('8020', '8021', '802C'). The JPEG streams were recovered with a
small C tool (`fmp2objects`) linked against fmptools' own parser:

1. Walk blocks in **file (sector-id) order**, not B-tree leaf order.
2. In each block's chunk chain, collect `FMP_CHUNK_DATA_SEGMENT` chunks
   (code 0x07: 1 byte segment index + 2-byte big-endian length + payload).
   Segment payloads are stored RAW (not XOR-0x5A).
3. Group segments by the full path key they belong to; the JPEG streams live
   under sub-path key 0x4A504547 ("JPEG").
4. Concatenate segments per (path, segment index) and verify with PIL.

Recovered streams:

| Recovered object | Size | Embedded name / EXIF | Record |
|---|---|---|---|
| obj 160 | 3024×4032 | "Camera 2023-03-30 6.58.18.jpeg" | 富士山春 (token 8020) |
| obj 161 | 945×1260 | "C51A0008-… 2023-06-05 6.18.37.jpeg" | 富士山夏 (token 8021) |
| obj 172 | 3024×4032 | iPhone 13 Pro Max, EXIF 2023:06:26 10:14:15 | 現場写真 (token 802C) |

The token→object mapping is order-based; it is corroborated by EXIF: the
現場写真 JPEG's EXIF DateTime (2023:06:26 10:14:15) matches its record's
作成情報タイムスタンプ (2023/06/26 10:14:12) to the minute, and the two 富士山
photos match their respective record stamps (2023/06/09, 2023/06/13).

The recovered JPEGs ship in `Resources/photos/` and are read into the picture
fields by `SeedData` (mapping keyed by the records' `fmId`).

## UI mapping

| FileMaker layout / script | 4D form / method |
|---|---|
| 現場一覧 (現場_一覧) | `SiteList` — list box with 現場名/郵便番号/住所/撮影枚数/最終撮影日, 現場を追加, 写真一覧 |
| 現場_詳細 (現場情報) | `SiteDetail` — fields + related photo list + 撮影を開始 |
| 写真一覧 (写真_一覧) | `PhotoList` — thumbnail list, 検索 / 全て表示 |
| 写真_詳細 (写真の内容) | `PhotoDetail` — picture + fields, 写真を拡大 |
| 写真_撮影 | `PhotoCapture` — desktop equivalent of the FileMaker Go camera loop: ファイルを選択して追加 (READ PICTURE FILE), 撮影を終了 |
| 写真を拡大 | `PhotoZoom` |
| menu bar (現場一覧 / 写真一覧 / About / info / アンケート) | `menus.json` bar 1: 現場写真管理 menu with 現場一覧 / 写真一覧 / About (`m_SiteList` / `m_PhotoList` / `m_About`); info/アンケート (survey) items dropped — they are Claris-web specific |
| 現場の名前を設定 / 現場名が空の場合はタイムスタンプを設定 | `btnAdd` / `btnSave` object methods: empty 現場名 is replaced by the timestamp |
| 新規撮影処理 / 撮影処理 / 写真から撮影を追加 / 取り込み方法を確認 | `PhotoCapture` form + `btnFromFile`: 番号 continues the site's existing sequence |
| 撮影方法をリセット / 書き出しパスを設定 / エクスポート | not ported (FileMaker Go import/export plumbing) |

Window behaviour follows the 4dstartup pattern: one UI process, windows
reused by title, `DIALOG(...; *)` chains, Accept/Cancel actions on the
detail forms.

Menu wiring notes (both failures observed live on 21.2 and fixed):

* Every form carries the associated menu bar (`"menuBar": "Menu Bar #1"`),
  so the bar is installed automatically whenever a form window is
  frontmost; `SET MENU BAR(1)` in the start method keeps it after the
  last window closes.
* Menu item methods (`m_SiteList` / `m_PhotoList` / `m_About`) open their
  windows **directly in the current process**. An earlier version hopped
  through `CALL WORKER(1; …)`, which deadlocked: with a form displayed,
  worker 1 is busy inside its own `DIALOG` loop and the queued message
  never runs, so the menu appeared dead; with every window closed, the
  bar had no live process behind it. The direct open is a nested
  `DIALOG(...; *)` from a displayed form and a fresh window in idle
  process 1 otherwise.

## fmptools chokepoints hit on this file

1. **Chunk code 0x25** — written by FileMaker Pro 21.0.1 saves. Stock
   fmptools v0.2.3 errors out (`UNRECOGNIZED CODE 0x25 @ [783]`,
   `Error code: 11`, no output). The code appears in 7 blocks at payload
   offset [783], exactly where a POP (0x40) would be expected at the end of
   a truncated column-metadata block; skipping the single byte yields
   complete, valid data (verified: FK integrity, counts, timestamps, no PUA
   chars). A patched build (fprintf the 16-byte context to stderr, then
   `p++; continue;`) extracted everything.
2. **Container content is not exported** — fmp2json/fmp2sqlite give the
   container token only; see the fmp2objects recipe above.
3. **B-tree leaf order ≠ file order** — segment grouping must follow
   sector-id order; a naive file-offset walker mis-grouped segments and
   produced corrupt JPEG heads.

## Test evidence

* `test_all` (tool4d 21.2 LTS 100694, fresh data file): 13/13 PASS — counts,
  fmId provenance, 1toN/Nto1 relations, picture presence, 番号 sequence,
  all 7 forms load with their objects.
* `test_flow` (same engine): 9/9 PASS — filter logic, ORDA OR-query across
  the relation, 現場を追加 + empty-name→timestamp, 番号 continuation,
  integrity=reject on deleting a site with photos, cleanup.
* `Compile project` (arm64_macOS_lib + x86_64_generic): success, 0 errors.
* GUI captures of all 7 forms with full 4D 21.2 (100711), OCR-verified
  (macOS Vision, ja-JP): titles, list contents, computed 撮影枚数/最終撮影日,
  counts ("2件"/"3件"), and button labels all match the source app's
  vocabulary.
