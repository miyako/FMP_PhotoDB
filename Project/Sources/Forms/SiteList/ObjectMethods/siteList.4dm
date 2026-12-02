// 現場一覧 list box: double-click opens the site detail

Case of 
	: (FORM Event.code=On Double Clicked)
		If (Form.selectedSite#Null)
			OpenWindow("SiteDetail"; "現場情報"; New object("site"; \
				ds.Sites.query("fmId = :1"; Form.selectedSite.fmId).first()); True)
			Sites_reload("")
		End if 
End case
