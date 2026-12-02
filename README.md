# FMP_PhotoDB — 現場写真管理 (4D port)

A 4D 21.2 port of the Claris FileMaker sample app **0123 「現場写真管理 App」**
(field photo management), originally by 株式会社データファーム and published by
Claris International Inc. at https://content.claris.com/jpapps/0123.

The original FileMaker file is **not** included (see `/Source/`, gitignored);
the schema, the sample records and the three container photos were extracted
from it with [fmptools](https://github.com/evanmiller/fmptools) and rebuilt as
a native 4D project. See [Documentation/Port-mapping.md](<Documentation/Port-mapping.md>)
for the full mapping, the container-picture recovery recipe and the fmptools
chokepoints hit along the way.

## What the app does

Sites (現場) hold photos (撮影写真) taken on site. The original app is built
around the FileMaker Go camera workflow; this port keeps the data model and
the desktop UI vocabulary, and replaces the camera step with a file picker
(`ファイルを選択して追加`).

| Form | Original layout | Content |
|---|---|---|
| `SiteList` | 現場一覧 | site list with computed 撮影枚数 / 最終撮影日, 現場を追加 |
| `SiteDetail` | 現場情報 | site fields, related photo list, 撮影を開始 |
| `PhotoList` | 写真一覧 | thumbnail list, 検索 / 全て表示 |
| `PhotoDetail` | 写真の内容 | picture + fields, 写真を拡大 |
| `PhotoZoom` | 写真を拡大 | large picture view |
| `PhotoCapture` | 写真_撮影 | capture loop: ファイルを選択して追加 / 撮影を終了 |

## Running

Open `Project/FMP_PhotoDB.4DProject` with 4D 21.2 (compatibilityVersion
`2102`). First launch seeds the sample data automatically (`SeedData`, from
`Resources/sampleData.json` + `Resources/photos/`); the menu bar has
現場一覧 / 写真一覧 / About.

Headless test (tool4d 21.2):

```sh
tool4d --startup-method=test_all \
  --project="$PWD/Project/FMP_PhotoDB.4DProject" \
  --data="$PWD/Data/data.4DD" --create-data
# PASS … SUMMARY pass=13 fail=0
```

`test_flow` exercises the button logic without UI (9/9 PASS), `compileTest`
dumps a whole-project `Compile project` result to `compile.json`.

GUI screenshots (full 4D, `dialog_screenshot_with_data` chain) are in
`output/`:

![現場一覧](<Documentation/screenshots/shot_SiteList.png>)
![写真一覧](<Documentation/screenshots/shot_PhotoList.png>)
![現場情報](<Documentation/screenshots/shot_SiteDetail.png>)
![写真の内容](<Documentation/screenshots/shot_PhotoDetail.png>)
![撮影](<Documentation/screenshots/shot_PhotoCapture.png>)

## Schema

`Sites` ← `Photos` (ORDA `site` / `photos`), plus `AppSettings`. FileMaker's
UUID primary keys are preserved verbatim in `fmId` columns; the 4D keys are
longint autosequences (Text PKs and UUID-flavoured relation endpoints are
not usable on 21.2 — see the port-mapping doc).

## Credits

- Original app: 株式会社データファーム (datafarm.jp), Claris sample app 0123.
- Extraction: [fmptools](https://github.com/evanmiller/fmptools) (MIT) —
  stock v0.2.3 needs a one-line patch for files saved by FileMaker Pro
  21.0.1 (unknown chunk code 0x25); see the port-mapping doc.
