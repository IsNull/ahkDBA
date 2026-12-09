/**************************************
base classes
***************************************
*/

global null := 0	; for better readability

/*
Check for same (base) Type
*/
is(obj, type){

  ;MsgBox % "is: " typeof(obj) " =? " typeof(type)

  if(IsObject(type))
  type := typeof(type)

  if( type == "" )
  throw Exception("ArgumentException: type is not a valid class/name!`n`tObject: " typeof(obj),-1)

  while(IsObject(obj)){
    if(obj.__Class == type){
      return true
    }
    obj := obj.base
  }
  return false
}

/*
* Returns the type of the given Object
*/
typeof(obj){
  if(IsObject(obj)){
    cls := obj.__Class

    if(cls != "")
    return cls

    while(IsObject(obj)){
      if(obj.__Class != ""){
        return obj.__Class
      }
      obj := obj.base
    }
    return "Object"
  }
  return "NonObject value(" obj ")"
}

inheritancePath( obj ){
  itree := []

  if(IsObject(obj)){

    ipath := "inheritance tree`n`n"

    while(IsObject(obj )){
      itree[A_index] := (Trim(obj.__Class) != "") ? obj.__Class : "{}"
      obj := obj.base
    }
    cnt := itree.MaxIndex()
    for i,cls in itree
    {
      j := cnt - (i - 1)
      ipath .= itree[j]

      if(i < cnt)
      {
        ipath .= "`n"
        loop % i
          ipath .= "   "
        ipath .= ">"
      }
    }
  }else
    ipath := "NonObject"

  return ipath
}


IsObjectMember(obj, memberStr){
  if(IsObject(obj)){
    return ObjHasKey(obj, memberStr) || IsMetaProperty(memberStr)
  }
}

/*
* Checks if the given property Name a reserved meta property name?
*/
IsMetaProperty(propertyName){
  static metaProps := ["base","__New","__Get","__Set","__Class"]
  return Contains(metaProps, propertyName)
}

/*
* Returns the exception detail as formated string
*/
ExceptionDetail(e) {
  What := e.What
  Message := e.Message
  File := e.File
  Line := e.Line
  return "Exception Detail:`n" What "`n"  Message "`n`nin:`t" File "`nLine:`t" Line
}

GetLastTextFile() {
    Folder := "C:\App\Tlog"
    LastFile := ""
    LastTime := ""

    Loop, Files, %Folder%\*.log, F
    {
        if (A_LoopFileTimeModified > LastTime) {
            LastTime := A_LoopFileTimeModified
            LastFile := A_LoopFileFullPath
        }
    }

    return LastFile
}
; ---------- SQL error log (same format as yours) ----------
SQL_LogError(error)
{
    LastFile := "C:\App\Tlog\" A_DD "\" A_MM "\" A_YYYY
    error := RegExReplace(error, "\s*[\r\n]+\s*", " ") ; One error = one line
    currentS := A_DD "/" A_MM "/" A_YYYY "--" A_Hour ":" A_Min ":" A_Sec " >>>> ERROR : " error
}

; ---------- full ADO error text (the real MySQL/ODBC message is in Errors) ----------
ADO_ErrorText(adoConn, e = "")
{
  txt := ""
  if IsObject(e)
    txt := e.Message " " e.Extra
  try
  {
    if IsObject(adoConn)
      for objErr in adoConn.Errors
        txt .= " | ADO Error " objErr.Number " SQLState:" objErr.SQLState " Native:" objErr.NativeError " " objErr.Description
  }
  return txt
}

Contains(list, value){
  for each, item in list
    if(item = value)
  return true
  return false
}



/**
* Provides some common used Exception Templates
*
*/
class Exceptions
{
  NotImplemented(name=""){
    return Exception("A not implemented Method was called." (name != "" ? ": " name : "") ,-1)
  }

  MustOverride(name=""){
    return Exception("This Method must be overriden" (name != "" ? ": " name : "")  ,-1)
  }

  ArgumentException(furtherInfo=""){
    return Exception("A wrong Argument has been passed to this Method`n" furtherInfo,-1)
  }
}


;Base
{
  "".base.__Call := "Default__Warn"
  "".base.__Set  := "Default__Warn"
  "".base.__Get  := "Default__Warn"

  Default__Warn(nonobj, p1="", p2="", p3="", p4="")
  {
    e := Exception("", -1) ; the line that called a method / property on a non-object (e.g. on a failed query result)
    SQL_LogError("A non-object value was improperly invoked. Value: '" nonobj "' Member: '" p1 "' | File: " e.File " Line: " e.Line)
  }
}