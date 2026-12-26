-- 将已创建的 Supabase Auth 用户绑定到汁所库存系统角色
-- 在 Supabase Dashboard → SQL Editor 中执行

insert into public.profiles (id, display_name, role)
values
  ('36dba7d4-c2af-4dcf-b995-5b73c52929d7'::uuid, '老板', 'owner'),
  ('e0300be5-ca76-4b39-a67e-297044ef9ff4'::uuid, '员工', 'staff')
on conflict (id) do update
set display_name = excluded.display_name,
    role = excluded.role;

-- 验证角色绑定结果
select id, display_name, role
from public.profiles
where id in (
  '36dba7d4-c2af-4dcf-b995-5b73c52929d7'::uuid,
  'e0300be5-ca76-4b39-a67e-297044ef9ff4'::uuid
)
order by role;
