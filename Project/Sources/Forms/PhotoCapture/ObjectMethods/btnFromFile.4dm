// ファイルを選択して追加 — desktop equivalent of 写真から撮影を追加.
// Asks for a picture file, stores it as a new 撮影写真 record of the
// current site with the next 番号, and adds it to the session list.

var $path : Text
var $pic : Picture
var $stamp : Text
var $maxNumber : Integer
var $e : Object

$path:=Select document("写真ファイルを選択"; "JPEG;PNG;HEIC"; "写真ファイルを選択"; 0)
If (OK=0)
	return 
End if 

READ PICTURE FILE($path; $pic)
If (OK=0)
	return 
End if 

// 番号 continues the site's existing sequence (FileMaker's 番号 field)
$maxNumber:=0
For each ($e; Form.site.photos)
	If ($e.number>$maxNumber)
		$maxNumber:=$e.number
	End if 
End for each 

$stamp:=String(Current date)+" "+String(Current time)
$e:=ds.Photos.new()
$e.siteID:=Form.site.id
$e.siteFmRef:=""
$e.number:=$maxNumber+1
If (Form.newTitle="")
	$e.photoTitle:=$stamp
Else 
	$e.photoTitle:=Form.newTitle
End if 
$e.photo:=$pic
$e.createdStamp:=$stamp
$e.createdBy:=Current user
$e.updatedStamp:=$stamp
$e.updatedBy:=Current user
$e.save()

Form.sessionPhotos.push(New object(\
	"photoTitle"; $e.photoTitle; \
	"createdStamp"; $e.createdStamp))
Form.newTitle:=""
