// Refreshes the computed values and the related-photo list of 現場情報.
// 撮影枚数 and 最終撮影日 are FileMaker calculations in the source.

var $p : Object
var $lastStamp : Text
var $photos : Collection

$lastStamp:=""
$photos:=New collection()
For each ($p; Form.site.photos.orderBy("createdStamp asc"))
	$photos.push(New object(\
		"fmId"; $p.fmId; \
		"photoTitle"; $p.photoTitle; \
		"createdStamp"; $p.createdStamp))
	$lastStamp:=$p.createdStamp
End for each 

Form.photos:=$photos
Form.photoCount:=String($photos.length)
Form.lastPhotoDate:=Substring($lastStamp; 1; 10)
Form.selectedPhoto:=Null
