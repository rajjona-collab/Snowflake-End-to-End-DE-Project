use role sysadmin;
use warehouse compute_wh;
 --create a database and schema
create or replace database cricket;
create or replace schema cricket.land;
create or replace schema cricket.raw;
create or replace schema cricket.clean;
create or replace schema cricket.consumption;

show schemas;

--change context
use schema cricket.land;

--create json file format
create or replace file format cricket.land.my_json_format
type = json
null_if = ('\\n','null','')
strip_outer_array = true
comment ='json file formar with outer strip array flag true';

--creating internal stage
create or replace stage cricket.land.my_stg;

list @cricket.land.my_stg;

list @my_stg/cricket/json;
--quick check if data is cominin corretly or not

select t.$1
from @my_stg/cricket/json/1384401.json (file_format => 'my_json_format') t;

select t.$1:meta::variant as meta,
        t.$1:info::variant as info,
        t.$1:innings::array as innings,
        metadata$filename as filename,
        metadata$file_row_number as int,
        metadata$file_last_modified as stg_modified_ts
from @my_stg/cricket/json/1384401.json (file_format => 'my_json_format') t;

--to check all files data

select t.$1:meta::variant as meta,
        t.$1:info::variant as info,
        t.$1:innings::array as innings,
        metadata$filename as filename,
        metadata$file_row_number as int,
        metadata$file_last_modified as stg_modified_ts
from @my_stg/cricket/json (file_format => 'my_json_format') t;

select * from table(infer_schema(LOCATION => '@my_stg' , FILE_FORMAT => 'my_json_format', files => '1384401.json'));

select array_agg(object_construct(*)) 
from table(infer_schema(LOCATION => '@my_stg/cricket/json' , FILE_FORMAT => 'my_json_format', files => '1384401.json'));

