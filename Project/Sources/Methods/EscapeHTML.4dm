// EscapeHTML -- make user-entered text safe for the local HTML readiness brief.
#DECLARE($text : Text) -> $out : Text
$out:=Replace string($text; "&"; "&amp;")
$out:=Replace string($out; "<"; "&lt;")
$out:=Replace string($out; ">"; "&gt;")
$out:=Replace string($out; "\""; "&quot;")
