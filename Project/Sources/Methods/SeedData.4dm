// Seeds the database from Resources/sampleData.json, which was generated from
// the original 現場写真管理 App.fmp12 dump (fmp2sqlite; see Documentation/Port-mapping.md).
// The original FileMaker UUID primary keys are kept verbatim in each table's
// fmId column (provenance); 4D longint ids are assigned by autosequence and
// the foreign key (撮影写真.現場_serial → 現場.主キー, both UUIDs in the source)
// is resolved here through an fmId→id map.
//
// The three container pictures lost their FileMaker container wrapper during
// extraction (see Documentation/Port-mapping.md); the recovered JPEG streams
// ship in Resources/photos/ and are read into the picture fields here.
// Runs only when the database is empty.

#DECLARE($silent : Boolean)

var $data : Object
var $file : 4D.File

If (ds.Sites.all().length>0)
	If (Not($silent))
		ALERT("サンプルデータは既に登録されています。")
	End if 
	return 
End if 

$file:=File("/RESOURCES/sampleData.json")
If (Not($file.exists))
	If (Not($silent))
		ALERT("sampleData.json が見つかりません。")
	End if
	return
End if 

$data:=JSON Parse($file.getText())

// --- pass 1: parents (no foreign keys)
ds.Sites.fromCollection($data.sites)
ds.AppSettings.fromCollection($data.settings)

// fmId → id lookup map
var $siteIds : Object
$siteIds:=New object()

var $e : Object
For each ($e; ds.Sites.all())
	$siteIds[$e.fmId]:=$e.id
End for each 

// --- pass 2: children (foreign key resolved from the fmId map)
var $rows : Collection
var $row : Object

$rows:=New collection()
For each ($row; $data.photos)
	$rows.push(New object("fmId"; $row.fmId; \
		"siteID"; Num($siteIds[$row.siteFmId]); \
		"siteFmRef"; $row.siteFmId; \
		"number"; $row.number; \
		"serialNumber"; $row.serialNumber; \
		"photoTitle"; $row.photoTitle; \
		"nextPhotoTitle"; $row.nextPhotoTitle; \
		"note"; $row.note; \
		"createdStamp"; $row.createdStamp; \
		"createdBy"; $row.createdBy; \
		"updatedStamp"; $row.updatedStamp; \
		"updatedBy"; $row.updatedBy))
End for each 
ds.Photos.fromCollection($rows)

// --- pass 3: pictures (recovered container JPEG streams)
var $photoFiles : Object
$photoFiles:=New object()
// token→object mapping established in Documentation/Port-mapping.md:
// container token 8020 → 富士山春, 8021 → 富士山夏, 802C → 現場写真
$photoFiles["3002FBEE-20D4-444C-8BE6-C525C795DE49"]:="富士山春.jpg"
$photoFiles["CEC015DD-1480-49F3-904E-521CF6ABD6D7"]:="富士山夏.jpg"
$photoFiles["2A41FB37-0B7B-4071-82DA-F56837316878"]:="現場写真.jpg"

var $photosFolder : 4D.Folder
$photosFolder:=Folder(fk resources folder).folder("photos")

var $pic : Picture
For each ($e; ds.Photos.all())
	If ($photoFiles[$e.fmId]#Null)
		$file:=$photosFolder.file($photoFiles[$e.fmId])
		If ($file.exists)
			READ PICTURE FILE($file.platformPath; $pic)
			$e.photo:=$pic
			$e.save()
		End if 
	End if 
End for each 
