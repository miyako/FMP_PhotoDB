// Builds Form.sites for the 現場一覧 list box.
// 撮影枚数 and 最終撮影日 are FileMaker calculations in the source
// (empty in the fmp12 dump because they were unstored); they are computed
// here from the related photos, matching what the original app displayed.

#DECLARE($filter : Text)

var $sites : Collection
$sites:=New collection()

var $site : Object
var $photos : Collection
var $lastStamp : Text
var $p : Object

If ($filter=Null)
	$filter:=""
End if 

For each ($site; ds.Sites.all().orderBy("createdStamp asc"))
	If ($filter="") | ((Position($filter; $site.name)>0) | (Position($filter; $site.address)>0))
		$lastStamp:=""
		$photos:=New collection()
		For each ($p; $site.photos.orderBy("createdStamp asc"))
			$photos.push(New object(\
				"fmId"; $p.fmId; \
				"photoTitle"; $p.photoTitle; \
				"createdStamp"; $p.createdStamp; \
				"photo"; $p.photo))
			$lastStamp:=$p.createdStamp
		End for each 
		$sites.push(New object(\
			"fmId"; $site.fmId; \
			"name"; $site.name; \
			"postalCode"; $site.postalCode; \
			"address"; $site.address; \
			"photoCount"; $photos.length; \
			"lastPhotoDate"; Substring($lastStamp; 1; 10); \
			"photos"; $photos))
	End if 
End for each 

Form.sites:=$sites
Form.countText:=String($sites.length)+" 件"
Form.selectedSite:=Null
