use role sysadmin;
use warehouse compute_wh;
use schema cricket.clean;

--version 1 extract wlwmwnts from the innings array

select
 m.info:match_type_number::int as match_type_number,
 m.innings
 from cricket.raw.match_raw_tbl m
 where match_type_number = 4670;

 --flatten innings 

 select
 m.info:match_type_number::int as match_type_number,
 i.*
 from cricket.raw.match_raw_tbl m,
 lateral flatten(input => m.innings) i
 where match_type_number = 4670;

select
 m.info:match_type_number::int as match_type_number,
 i.value:team::text as team_name,
 i.*
 from cricket.raw.match_raw_tbl m,
 lateral flatten(input => m.innings) i
  where match_type_number = 4670;

  --KEY filed is empty - extract the "value" field from the innings output

  select
 m.info:match_type_number::int as match_type_number,
 i.value:team::text as team_name,
 i.*
 from cricket.raw.match_raw_tbl m,
 lateral flatten(input => m.innings) i
  where match_type_number = 4670;

 --still key field is empty - extract value field
select
 m.info:match_type_number::int as match_type_number,
 i.value:team::text as team_name,
 --o.value:overs::text as overs,
 o.*
 from cricket.raw.match_raw_tbl m,
 lateral flatten(input => m.innings) i,
 lateral flatten (input => i.value:overs)o
  where match_type_number = 4670;
  
----still key field is empty - extract value field
select
 m.info:match_type_number::int as match_type_number,
 i.value:team::text as team_name,
 o.value:overs::text as overs,
 d.*
 from cricket.raw.match_raw_tbl m,
 lateral flatten(input => m.innings) i,
 lateral flatten (input => i.value:overs)o,
 lateral flatten(input => o.value:deliveries)d
  where match_type_number = 4670;

  ----still key field is empty - extract value field
select
 m.info:match_type_number::int as match_type_number,
 i.value:team::text as team_name,
 o.value:over::text as over,
 d.value:batter::text as batter,
 d.value:bowler:: text as bowler,
 d.value:non_striker::text as non_striker,
 d.value:runs.batter::text as runs,
 d.value:runs.extras::text as extras,
 d.value:runs.total::text as total,
from cricket.raw.match_raw_tbl m,
lateral flatten(input => m.innings) i,
lateral flatten (input => i.value:overs)o,
lateral flatten(input => o.value:deliveries)d
where match_type_number = 4670;

--to get extra values classification
--by default lateral flatten is equi join, so spicy outer at the last lateral flatten
select
 m.info:match_type_number::int as match_type_number,
 i.value:team::text as team_name,
 o.value:over+1::text as over,
 d.value:batter::text as batter,
 d.value:bowler:: text as bowler,
 d.value:non_striker::text as non_striker,
 d.value:runs.batter::text as runs,
 d.value:runs.extras::text as extras,
 d.value:runs.total::text as total,
--e.*
 e.key::text as extra_type,
 e.value::number as extra_runs,
from cricket.raw.match_raw_tbl m,
lateral flatten(input => m.innings) i,
lateral flatten (input => i.value:overs)o,
lateral flatten(input => o.value:deliveries)d,
lateral flatten(input => d.value:extras ,outer => TRUE) e 
where match_type_number = 4670;

--to get wickets information
select
 m.info:match_type_number::int as match_type_number,
 i.value:team::text as team_name,
 o.value:over+1::text as over,
 d.value:batter::text as batter,
 d.value:bowler:: text as bowler,
 d.value:non_striker::text as non_striker,
 d.value:runs.batter::text as runs,
 d.value:runs.extras::text as extras,
 d.value:runs.total::text as total,
-- w.*,
 w.value:player_out::text as player_out,
 w.value:kind::text as action,
 w.value:fielders.name::text as fielder_name,
--e.*
 e.key::text as extra_type,
 e.value::number as extra_runs,
from cricket.raw.match_raw_tbl m,
lateral flatten(input => m.innings) i,
lateral flatten (input => i.value:overs)o,
lateral flatten(input => o.value:deliveries)d,
lateral flatten(input => d.value:extras ,outer => TRUE) e,
lateral flatten(input => d.value:wickets,outer => TRUE)w,
where match_type_number = 4670;

--create table final version
create or replace table cricket.clean.delivery_clean_tbl as
select
 m.info:match_type_number::int as match_type_number,
 i.value:team::text as team_name,
 o.value:over+1::text as over,
 d.value:batter::text as batter,
 d.value:bowler:: text as bowler,
 d.value:non_striker::text as non_striker,
 d.value:runs.batter::text as runs,
 d.value:runs.extras::text as extras,
 d.value:runs.total::text as total,
 w.value:player_out::text as player_out,
 w.value:kind::text as action,
 w.value:fielders.name::text as fielder_name,
 e.key::text as extra_type,
 e.value::number as extra_runs,
 --
 stg_file_name,
 stg_file_row_number,
 stg_file_hashkey,
 stg_modified_ts,
from cricket.raw.match_raw_tbl m,
lateral flatten(input => m.innings) i,
lateral flatten (input => i.value:overs)o,
lateral flatten(input => o.value:deliveries)d,
lateral flatten(input => d.value:extras ,outer => TRUE) e,
lateral flatten(input => d.value:wickets,outer => TRUE)w;


select distinct match_type_number from cricket.clean.delivery_clean_tbl;

desc table cricket.clean.delivery_clean_tbl;

alter table cricket.clean.delivery_clean_tbl
modify column match_type_number set not null;

alter table cricket.clean.delivery_clean_tbl
modify column team_name set not null;

alter table cricket.clean.delivery_clean_tbl
modify column over set not null;

alter table cricket.clean.delivery_clean_tbl
modify column batter set not null;

alter table cricket.clean.delivery_clean_tbl
modify column bowler set not null;

alter table cricket.clean.delivery_clean_tbl
modify column NON_STRIKER set not null;

--fk relationships
alter table cricket.clean.delivery_clean_tbl
add constraint fk_delivery_match_id
foreign key (match_type_number)
references cricket.clean.match_detail_clean(match_type_number)


