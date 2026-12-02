// 開く button — opens the selected site

If (Form.selectedSite#Null)
	OpenWindow("SiteDetail"; "現場情報"; New object("site"; \
		ds.Sites.query("fmId = :1"; Form.selectedSite.fmId).first()); True)
	Sites_reload("")
End if 
