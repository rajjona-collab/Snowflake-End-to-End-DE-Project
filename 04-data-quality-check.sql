use role sysadmin;
use warehouse compute_wh;
use schema cricket.clean;


select * from cricket.clean.match_detail_clean
where match_type_number = 4678;

select * from cricket.clean.delivery_clean_tbl;

select * from cricket.clean.player_clean_tbl;

select 
team_name,
batter,
sum(runs) 
from cricket.clean.delivery_clean_tbl
where match_type_number = 4678
group by team_name,batter
order by 1,2,3 desc;

select
team_name,
sum(runs) +sum(extra_runs) as total_runs
from cricket.clean.delivery_clean_tbl
where match_type_number = 4678
group by team_name;

CRICKET.RAW.MATCH_RAW_TBL