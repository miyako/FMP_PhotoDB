// menu bar: 現場一覧

#DECLARE($params : Object)

If (Count parameters=0)
	CALL WORKER(1; Current method name; {})
	return 
End if 

OpenWindow("SiteList"; "現場一覧"; $params; False)
