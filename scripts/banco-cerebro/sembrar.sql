with ins as (
  insert into n8n_chat_histories (session_id, message)
  select $1, m from json_array_elements($2::json) m
  returning 1
)
select count(*) as sembrados from ins;
