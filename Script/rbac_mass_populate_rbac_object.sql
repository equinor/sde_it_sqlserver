/*****************************************************************
*  Package Info
*   Author          : $Author: JOTHOR $
*   Original Date   : $Date: 2026-12-01 $
*   Last Modified   : $Modtime: $
*   Archive Name    : $Archive: $
*   Description     : $Header: 
*   Revision History: $Revision: 1.0 $
*   Tag name        : $Name:  $
*   Workfile        : $Workfile: $
*****************************************************************
* Description
* Mass populating of sde_it.rbac_object
* Set database and debug values (5 turns on debug whilst 1 turns off)
* @lObjectType: null implies all types, but possible to target object type.
* Adjust cursor definitiont your needs.
*****************************************************************
* Log
* Date   Description                                     Done by
*
*****************************************************************/
begin
   declare @lDatabase nvarchar(200) = 'geoxequinor' 
        ,@lSchema nvarchar(200)
        ,@lObjectType nvarchar(100) = null
        ,@lDg int = 5;  --debug
   declare  cur_data cursor for select name from sys.schemas s
      where name not like 'db%' 
      and name not in ('guest','INFORMATION_SCHEMA','sys','st_documentum_read') 
      --and name='transit'
      order by name;
   exec sde_it.errorhandler_setlevel @lDg;
   open  cur_data;
   fetch next from cur_data into @lSchema;
   while (@@fetch_status = 0)
   begin 
      print 'Loading '+@lSchema+'.';
      exec sde_it.rbac_load_objects @lDatabase,@lSchema, @lObjectType;
      fetch next from cur_data into @lSchema;
   end;
   exec sde_it.errorhandler_setlevel 1;
   close cur_data;
   deallocate cur_data;
end;
