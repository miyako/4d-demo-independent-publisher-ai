// CompileTest -- whole-project compile for tool4d. Writes compile.json next to Project/.
MESSAGES OFF
var $result : Object:=Compile project({targets: ["arm64_macOS_lib"; "x86_64_generic"]})
File("/PACKAGE/compile.json").setText(JSON Stringify($result; *))
QUIT 4D
