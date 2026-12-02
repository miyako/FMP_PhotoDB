// returns the form data object for dialog_screenshot_with_data captures

#DECLARE($formName : Text) : Object

Case of 
	: ($formName="SiteDetail")
		return New object("site"; ds.Sites.query("name = :1"; "富士山").first())
	: ($formName="PhotoDetail")
		return New object("photo"; ds.Photos.query("photoTitle = :1"; "富士山春").first())
	: ($formName="PhotoCapture")
		return New object("site"; ds.Sites.query("name = :1"; "富士山").first())
	: ($formName="PhotoZoom")
		return New object("photo"; ds.Photos.query("photoTitle = :1"; "富士山春").first().photo; \
			"title"; "富士山春")
End case 
return {}
