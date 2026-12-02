//%attributes = {"invisible":true}
// compile check endpoint (4dcli skill): compiles the whole project and dumps
// the result to /PACKAGE/compile.json, then quits.

MESSAGES OFF
var $r : Object:=Compile project({targets: ["arm64_macOS_lib"; "x86_64_generic"]})
File("/PACKAGE/compile.json").setText(JSON Stringify($r; *))
QUIT 4D
