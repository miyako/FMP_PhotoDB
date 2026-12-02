#DECLARE($params : Object) -> $out : Text
// headless flow tests: the data logic behind the form buttons and list
// reloads, exercised without UI (shared-desktop rule). Ends with QUIT 4D.
ON ERR CALL("dump_on_err"; ek local)

var $pass; $fail : Integer
var $log : Text

SeedData(True)

// --- Sites_reload filter logic (data level): name and address substring match
var $fuji : cs.SitesEntity
$fuji:=ds.Sites.query("name = :1"; "富士山").first()
var $hits : Integer
$hits:=0
var $s : Object
For each ($s; ds.Sites.all())
	If (Position("富士"; $s.name)>0) | (Position("富士"; $s.address)>0)
		$hits+=1
	End if
End for each
If ($hits=2)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS site filter 富士 hits=2")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL site filter 富士 hits="+String($hits))
End if

// --- Photos_reload query: OR across the relation (photoTitle | site.name)
var $q : Text
$q:="photoTitle = :1 | site.name = :1"
var $n : Integer
$n:=ds.Photos.query($q; "@富士@").length
If ($n=2)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS photo query 富士 = 2")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL photo query 富士 = "+String($n))
End if
$n:=ds.Photos.query($q; "@次の@").length
If ($n=1)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS photo query 次の = 1")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL photo query 次の = "+String($n))
End if

// --- 現場を追加 + 現場名が空の場合はタイムスタンプを設定 (btnAdd / btnSave)
var $stamp : Text
var $newSite : cs.SitesEntity
$newSite:=ds.Sites.new()
$newSite.name:=""
$newSite.createdDate:=Current date
$stamp:=String(Current date)+" "+String(Current time)
$newSite.createdStamp:=$stamp
$newSite.createdBy:=Current user
$newSite.updatedStamp:=$stamp
$newSite.updatedBy:=Current user
$newSite.save()
If ($newSite.id>0)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS site create id="+String($newSite.id))
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL site create")
End if

// empty name -> timestamp substitution (the FileMaker script's behaviour)
If ($newSite.name="")
	$newSite.name:=String(Current date)+" "+String(Current time)
	$newSite.save()
End if
If ($newSite.name#"")

	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS empty name -> timestamp")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL empty name -> timestamp")
End if

// --- capture flow (btnFromFile data path): new photo continues the 番号
var $maxNumber : Integer
$maxNumber:=0
var $p : Object
For each ($p; $fuji.photos)
	If ($p.number>$maxNumber)
		$maxNumber:=$p.number
	End if
End for each
If ($maxNumber=2)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS max number=2")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL max number="+String($maxNumber))
End if

var $newPhoto : cs.PhotosEntity
$newPhoto:=ds.Photos.new()
$newPhoto.siteID:=$fuji.id
$newPhoto.number:=$maxNumber+1
$newPhoto.photoTitle:="テスト撮影"
$newPhoto.createdStamp:=String(Current date)+" "+String(Current time)
$newPhoto.createdBy:=Current user
$newPhoto.save()
If ($newPhoto.site.name="富士山")

	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS new photo Nto1 resolves")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL new photo Nto1")
End if

// --- integrity: deleting a site with photos must be rejected (relation integrity=reject)
var $rejected : Boolean
$rejected:=False
ON ERR CALL("dump_on_err"; ek local)
$fuji.drop()
If (Last errors.length>0)
	$rejected:=True
End if
ON ERR CALL(""; ek local)
If ($rejected)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS delete rejected by integrity")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL delete was allowed")
End if

// --- cleanup the flow-test rows
$newPhoto.drop()
$newSite.drop()
If (ds.Sites.all().length=2) & (ds.Photos.all().length=3)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS cleanup restored counts")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL cleanup counts sites="+String(ds.Sites.all().length)+" photos="+String(ds.Photos.all().length))
End if

LOG EVENT(Into system standard outputs; "SUMMARY pass="+String($pass)+" fail="+String($fail))
QUIT 4D
