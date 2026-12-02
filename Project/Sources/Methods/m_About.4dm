// menu bar: About 現場写真管理

#DECLARE($params : Object)

If (Count parameters=0)
	CALL WORKER(1; Current method name; {})
	return 
End if 

OpenWindow("About"; "現場写真管理 について"; $params; True)
