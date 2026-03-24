use role sysadmin;
use warehouse compute_wh;
use schema cricket.raw;

--create table inside the raw layer

create or replace transient table cricket.raw.match_raw_tbl(
meta object not null,
info variant not null,
innings array not null,
stg_file_name text not null,
stg_file_row_number int not null,
stg_file_hashkey text not null,
stg_modified_ts timestamp not null
)
comment = 'This is raw table to store all the json data file with root elements extracted'
;

--SELECT CURRENT_ROLE(), CURRENT_DATABASE(), CURRENT_SCHEMA();

select * from cricket.raw.match_raw_tbl;

copy into cricket.raw.match_raw_tbl from
(
select t.$1:meta::object as meta,
        t.$1:info::variant as info,
        t.$1:innings::array as innings,
        --
        metadata$filename,
        metadata$file_row_number ,
        metadata$file_content_key,
        metadata$file_last_modified
from @cricket.land.my_stg (file_format => 'cricket.land.my_json_format') t
)
on_error = continue;

select * from CRICKET.RAW.MATCH_RAW_TBL limit 10;

---doesn't work

select * from table(infer_schema(LOCATION => '@cricket.land.my_stg' , FILE_FORMAT => 'cricket.land.my_json_format', files => '1384401.json'));

select array_agg(object_construct(*)) 
from table(infer_schema(LOCATION => '@cricket.land.my_stg' , FILE_FORMAT => 'cricket.land.my_json_format', files => '1384401.json'));




