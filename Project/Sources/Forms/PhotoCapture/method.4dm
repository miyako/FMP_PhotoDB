// 撮影 — form method. Desktop equivalent of the FileMaker Go camera loop
// (scripts 新規撮影処理 / 撮影処理 / 写真から撮影を追加): pictures are added
// from files with 番号 continuing the site's existing sequence.

Case of 
	: (FORM Event.code=On Load)
		Form.headerText:="撮影 — 現場: "+Form.site.name
		Form.newTitle:=""
		Form.sessionPhotos:=New collection()
End case
