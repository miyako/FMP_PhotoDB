// related photo list: double-click opens the photo detail

Case of 
	: (FORM Event.code=On Double Clicked)
		If (Form.selectedPhoto#Null)
			OpenWindow("PhotoDetail"; "写真の内容"; New object("photo"; \
				ds.Photos.query("fmId = :1"; Form.selectedPhoto.fmId).first()); True)
			SiteDetail_refresh()
		End if 
End case
