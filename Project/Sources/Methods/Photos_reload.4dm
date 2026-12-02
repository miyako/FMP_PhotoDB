// Builds Form.photos for the 写真一覧 list box.
// $filter: empty shows everything (FileMaker's 全て表示), otherwise a
// substring match against the photo title and the related site name.

#DECLARE($filter : Text)

var $photos : Collection
$photos:=New collection()

var $p : Object
var $query : Text

If ($filter=Null)
	$filter:=""
End if 

If ($filter="")
	For each ($p; ds.Photos.all().orderBy("createdStamp asc"))
		$photos.push(New object(\
			"fmId"; $p.fmId; \
			"photoTitle"; $p.photoTitle; \
			"siteName"; $p.site.name; \
			"createdStamp"; $p.createdStamp; \
			"photo"; $p.photo))
	End for each 
Else 
	$query:="photoTitle = :1 | site.name = :1"
	For each ($p; ds.Photos.query($query; "@"+$filter+"@").orderBy("createdStamp asc"))
		$photos.push(New object(\
			"fmId"; $p.fmId; \
			"photoTitle"; $p.photoTitle; \
			"siteName"; $p.site.name; \
			"createdStamp"; $p.createdStamp; \
			"photo"; $p.photo))
	End for each 
End if 

Form.photos:=$photos
Form.countText:=String($photos.length)+" 件"
Form.selectedPhoto:=Null
