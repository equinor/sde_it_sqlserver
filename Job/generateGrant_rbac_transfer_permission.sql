/*****************************************************************
*  Package Info
*   Author          : $Author: JOTHOR $
*   Original Date   : $Date: 2026-12-16 $
*   Last Modified   : $Modtime: $
*   Archive Name    : $Archive: $
*   Description     : $Header: 
*   Revision History: $Revision: 1.0 $
*   Tag name        : $Name:  $
*   Workfile        : $Workfile: $
*****************************************************************
* Description
* Side note: Don't quite understand why it works, but it does.
* Have to ensure the permissions (e.g. "select") are of the same type,
*   therefore casting to max length plus a bit more for safety.
*
* This will generate the grant statements.
* It is currently based upon the transition table rbac_transfer_permission.
* This table is used to import data into the Rbac tables
* Source data is in the spreadsheet:
*  https://statoilsrm.sharepoint.com/:x:/r/sites/TDIOGPortfolioAnalytics/_layouts/15/Doc.aspx?sourcedoc=%7BE3C9F507-32FD-42A9-9F14-28FB7BC8216D%7D&file=Permission-register.xlsx&action=default&mobileredirect=true
*****************************************************************
* Log
* Date   Description                                     Done by
* 
*****************************************************************

with xres as (select xrole,fqn_object,attr
	from (select xrole,x.xdatabase+'.'+ x.xschema+'.'+x.xobject as fqn_object
	   ,case when x.xselect='Y'  then cast('select' as nvarchar(15)) end as sel
		,case when x.xupdate='Y'  then cast('update' as nvarchar(15)) end as upd
		,case when x.xinsert='Y'  then cast('insert' as nvarchar(15)) end as ins
		,case when x.xdelete='Y'  then cast('delete' as nvarchar(15)) end as del
		,case when x.xexecute='Y' then cast('execute' as nvarchar(15)) end as lexe
      ,case when x.xcreate='Y'  then cast('create' as nvarchar(15)) end as lcrea
      ,case when x.xdrop='Y'    then cast('drop' as nvarchar(15))   end as ldrop
      ,case when x.xenable='Y'  then cast('enable' as nvarchar(15)) end as lean
      ,case when x.xdisable='Y' then cast('disable' as nvarchar(15))end as ldis
	  from sde_it.rbac_transfer_permission x
	  where x.xrole='r_geox_batch'
	 ) p
	unpivot 
		(attr for val in (sel,upd,ins,del,lexe,lcrea,ldrop,lean,ldis)
		)as xxx
   )
,xgrp as (select xrole,fqn_object,string_agg(attr,',') within group (order by fqn_object) as perm
	from xres
	group by fqn_object,xrole
)
--select * from xres;
--select * from xgrp;
select xrole,fqn_object 
  ,'grant '+perm+' on '+lower(fqn_object)+' to '+xrole+';' 
from xgrp
where fqn_object like 'GEOXEQUINOR.sde_adm%'
--and fqn_object like '%.VSU_PROSPECT_COUNTRY_MAPPING'