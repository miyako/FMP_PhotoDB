// 現場を追加 — FileMaker script 現場の名前を設定 /
// 現場名が空の場合はタイムスタンプを設定: a new site starts with an empty
// name; when it is left empty the timestamp is used instead.

var $site : Object
var $stamp : Text

$site:=ds.Sites.new()
$site.name:=""
$site.postalCode:=""
$site.address:=""
$site.building:=""
$site.note:=""
$site.createdDate:=Current date
$stamp:=String(Current date)+" "+String(Current time)
$site.createdStamp:=$stamp
$site.createdBy:=Current user
$site.updatedStamp:=$stamp
$site.updatedBy:=Current user
$site.save()

OpenWindow("SiteDetail"; "現場情報"; New object("site"; $site); True)
Sites_reload("")
