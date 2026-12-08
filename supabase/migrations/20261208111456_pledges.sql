create table pledges (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  name text,                 -- null = anonymous
  sins jsonb not null,       -- array of sin ids, e.g. ["drink","ex"]
  amount int not null,       -- euros
  charity text not null,     -- charity id from CONFIG
  -- anyone can insert, so reject rows that would break or spam the projector
  constraint sane check (
    amount between 1 and 1000
    and jsonb_typeof(sins) = 'array'
    and (name is null or char_length(name) <= 30)
    and charity in ('arche','bss','tierheim','dtb')
  )
);
alter table pledges enable row level security;
create policy "insert" on pledges for insert to anon with check (true);
create policy "read"   on pledges for select to anon using (true);
grant select, insert on pledges to anon;
