// 保存 — 現場名が空の場合はタイムスタンプを設定

var $stamp : Text

If (Form.site.name="")
	Form.site.name:=String(Current date)+" "+String(Current time)
End if 
$stamp:=String(Current date)+" "+String(Current time)
Form.site.updatedStamp:=$stamp
Form.site.updatedBy:=Current user
Form.site.save()
