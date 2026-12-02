// 保存

var $stamp : Text

$stamp:=String(Current date)+" "+String(Current time)
Form.photo.updatedStamp:=$stamp
Form.photo.updatedBy:=Current user
Form.photo.save()
