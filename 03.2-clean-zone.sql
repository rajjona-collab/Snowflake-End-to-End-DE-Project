use role sysadmin;
use warehouse compute_wh;
use schema cricket.clean;

--extract players
--version 1
select 
    raw.info:match_type_number::int as match_type_number,
    raw.info:players,
    raw.info:teams
from cricket.raw.match_raw_tbl raw;

select 
    raw.info:match_type_number::int as match_type_number,
    raw.info:players,
    raw.info:teams
from cricket.raw.match_raw_tbl raw
where match_type_number = 4678;

--flattn the players block version 2
select raw.info:match_type_number::int as match_type_number,
p.* 
--p.key::text as country
from cricket.raw.match_raw_tbl raw,
lateral flatten(input => raw.info:players) p
where match_type_number = 4678;

--version 3
select raw.info:match_type_number::int as match_type_number,
--p.* 
p.key::text as country
from cricket.raw.match_raw_tbl raw,
lateral flatten(input => raw.info:players) p
where match_type_number = 4678;

--version 4
select raw.info:match_type_number::int as match_type_number,
--p.* 
p.key::text as country,
--team.*
team.value::text as player_name
from cricket.raw.match_raw_tbl raw,
lateral flatten(input => raw.info:players) p,
lateral flatten(input => p.value)team
where match_type_number = 4678;

--version 5 create table for palyer
create or replace table cricket.clean.player_clean_tbl
as
select 
    raw.info:match_type_number::int as match_type_number,
    p.key::text as country,
    team.value::text as player_name,
    stg_file_name,
    stg_file_row_number,
    stg_file_hashkey,
    stg_modified_ts
from cricket.raw.match_raw_tbl raw,
lateral flatten(input => raw.info:players) p,
lateral flatten(input => p.value)team;

select * from cricket.clean.player_clean_tbl;

desc table cricket.clean.player_clean_tbl;

--add not null and fk relationships
alter table cricket.clean.player_clean_tbl
modify column match_type_number set not null;

alter table cricket.clean.player_clean_tbl
modify column country set not null;

alter table cricket.clean.player_clean_tbl
modify column player_name set not null;

alter table cricket.clean.match_detail_clean
add constraint pk_match_type_number primary key (match_type_number);

alter table cricket.clean.player_clean_tbl
add constraint fk_match_id
foreign key (match_type_number)
references cricket.clean.match_detail_clean (match_type_number);

desc table cricket.clean.player_clean_tbl;

select get_ddl('TABLE','cricket.clean.player_clean_tbl');

    
    
    