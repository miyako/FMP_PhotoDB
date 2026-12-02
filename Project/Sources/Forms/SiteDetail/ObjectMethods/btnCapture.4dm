// 撮影を開始 — moves to the capture layout (FileMaker: 撮影用レイアウトに移動)

OpenWindow("PhotoCapture"; "撮影"; New object("site"; Form.site); True)
SiteDetail_refresh()
