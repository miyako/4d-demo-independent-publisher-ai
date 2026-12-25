// EscapeHTML -- make user-entered text safe for the local HTML readiness brief.
#DECLARE($text : Text) -> $out : Text
$out:=Replace($text; "&"; "&amp;")
$out:=Replace($out; "<"; "&lt;")
$out:=Replace($out; ">"; "&gt;")
$out:=Replace($out; """"; "&quot;")
