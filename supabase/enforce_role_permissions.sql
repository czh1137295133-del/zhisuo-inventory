-- 汁所库存系统：进一步落实角色权限（可重复执行）
-- 普通员工、采购员工可以登记日常入库/出库/报损；只有老板可以登记 adjustment。

drop policy if exists "authorized insert transactions" on public.inventory_transactions;
create policy "role based insert transactions"
on public.inventory_transactions
for insert
to authenticated
with check (
  created_by = auth.uid()
  and public.current_role() in ('owner', 'purchaser', 'staff')
  and (type <> 'adjustment' or public.current_role() = 'owner')
);

-- 再次核验两个账号的角色
select id, display_name, role
from public.profiles
where id in (
  '36dba7d4-c2af-4dcf-b995-5b73c52929d7'::uuid,
  'e0300be5-ca76-4b39-a67e-297044ef9ff4'::uuid
)
order by role;
