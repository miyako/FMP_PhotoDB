// menu bar: 写真一覧

#DECLARE($params : Object)

If (Count parameters=0)
	CALL WORKER(1; Current method name; {})
	return 
End if 

OpenWindow("PhotoList"; "写真一覧"; $params; False)
