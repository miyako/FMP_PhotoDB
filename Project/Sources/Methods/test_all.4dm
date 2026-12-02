#DECLARE($params : Object) -> $out : Text
// headless test suite: seed + assertions; prints PASS/FAIL lines, ends with QUIT 4D
ON ERR CALL("dump_on_err"; ek local)

var $pass; $fail : Integer
var $log : Text

SeedData(True)

// --- counts
var $c : Object
$c:=New object()
$c.sites:=ds.Sites.all().length
$c.photos:=ds.Photos.all().length
$c.settings:=ds.AppSettings.all().length
If (($c.sites=2) & ($c.photos=3) & ($c.settings=1))
	$pass+=1
	$log:="PASS counts "+JSON Stringify($c)
Else
	$fail+=1
	$log:="FAIL counts "+JSON Stringify($c)
End if
LOG EVENT(Into system standard outputs; $log)

// --- provenance: original FileMaker UUIDs kept verbatim
var $fuji : cs.SitesEntity
$fuji:=ds.Sites.query("name = :1"; "富士山").first()
If ($fuji#Null)
	If ($fuji.fmId="528571E0-9180-4F07-AFA6-B177C8AFB99F")
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS site fmId verbatim")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL site fmId="+$fuji.fmId)
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL site 富士山 not found")
End if

// --- relation traversal 1toN (FileMaker relationship 現場»撮影写真)
If ($fuji#Null)
	If ($fuji.photos.length=2)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS 1toN photos="+String($fuji.photos.length))
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL 1toN photos="+String($fuji.photos.length))
	End if
	// Nto1: 撮影写真.現場_serial resolved to the site entity
	var $haru : cs.PhotosEntity
	$haru:=ds.Photos.query("photoTitle = :1"; "富士山春").first()
	If ($haru#Null)
		If ($haru.site.name="富士山")
			$pass+=1
			LOG EVENT(Into system standard outputs; "PASS Nto1 site.name=富士山")
		Else
			$fail+=1
			LOG EVENT(Into system standard outputs; "FAIL Nto1 site.name="+String($haru.site.name))
		End if
		// container pictures recovered from the fmp12 and seeded into the picture fields
		If ($haru.photo#Null)
			$pass+=1
			LOG EVENT(Into system standard outputs; "PASS photo picture present")
		Else
			$fail+=1
			LOG EVENT(Into system standard outputs; "FAIL photo picture Null")
		End if
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL photo 富士山春 not found")
	End if
End if

// --- 番号 sequence preserved from the source (1, 2, empty)
var $seq : Text
$seq:=""
var $p : Object
For each ($p; ds.Photos.all().orderBy("number asc"))
	$seq+=$p.photoTitle+"=" + String($p.number) + ";"
End for each 
If (Position("富士山春=1"; $seq)>0) & (Position("富士山夏=2"; $seq)>0) & (Position("現場写真="; $seq)>0)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS number sequence "+$seq)
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL number sequence "+$seq)
End if

// --- form structure: every form loads and exposes its objects
var $formNames : Collection
$formNames:=New collection("SiteList"; "SiteDetail"; "PhotoList"; "PhotoDetail"; "PhotoZoom"; "PhotoCapture"; "About")
var $formName : Text
ARRAY TEXT($names; 0)
var $ok : Boolean
For each ($formName; $formNames)
	$ok:=False
	ON ERR CALL("dump_on_err"; ek local)
	FORM LOAD($formName)
	FORM GET OBJECTS($names)
	FORM UNLOAD
	ON ERR CALL(""; ek local)
	If (Size of array($names)>0)
		$ok:=True
	End if
	If ($ok)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS form "+$formName+" objects="+String(Size of array($names)))
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL form "+$formName)
	End if
End for each 

LOG EVENT(Into system standard outputs; "SUMMARY pass="+String($pass)+" fail="+String($fail))
QUIT 4D
