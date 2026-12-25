# 汁所库存管理系统（MVP）

当前版本：商品档案、库存流水、实时余额汇总、基础登录与角色表。已从现有档案导入 93 项商品主数据；原表历史库存数没有导入，首次启用需盘点确认。

## 技术栈
- React + TypeScript + Vite（手机端响应式基础）
- Supabase Auth + Postgres + RLS
- 独立于马路卤家项目

## 本地运行
1. 安装 Node.js 20+
2. `npm install`
3. 项目已配置 `.env.local`，其中使用 Supabase Project URL 和 publishable key；如果换项目，再修改该文件。
4. 在 Supabase SQL Editor 依次执行 `supabase/schema.sql`、`supabase/seed_products.sql`
5. 在 Supabase Authentication 创建老板账号；复制 Auth 用户 UUID，在 SQL Editor 执行：
   `insert into public.profiles(id,display_name,role) values ('用户UUID','老板','owner');`
6. `npm run dev`

## 安全说明
- `.env.local` 已加入 `.gitignore`，不要提交到 Git。
- 当前配置的是 publishable key，可用于前端；绝不要把 `service_role` / secret key 放进前端或提交到 Git。
- 如果该项目已有真实业务数据，请先备份再执行 SQL。

## 当前功能边界
- 库存由流水汇总：入库/退货/正向调整增加；领用出库/报损减少。
- 当前界面已提供入库、出库、报损和调整流水；盘点审核、采购单、加工转换、批次保质期、采购预警仍属于下一迭代。
- 上线前需要进一步加固数据库函数和 RLS，尤其是盘点审核与老板角色首次初始化；不可直接把当前骨架当作已完成的生产系统。

## 初始化老板与员工角色

在 Supabase Dashboard → SQL Editor 中执行 `supabase/init_user_roles.sql`，将已创建的 Auth 用户绑定为老板（owner）和员工（staff）。执行后确认查询返回两条记录且角色正确。

## 角色权限补充

执行 `supabase/enforce_role_permissions.sql`，让数据库层面也限制只有 owner 能新增 `adjustment` 类型库存调整；员工仍可按权限登记日常入库、出库和报损。前端登录框支持输入 `admin` / `123`，分别映射到 Supabase Auth 邮箱 `admin@zhisuo.local` / `123@zhisuo.local`。如果创建 Auth 用户时使用的邮箱不是这两个值，需要同步修改 `src/App.tsx` 中的映射。
