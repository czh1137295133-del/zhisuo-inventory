# 汁所库存管理系统（GitHub Pages + Supabase）

## 本次新增
- 新增「批量登记」页面，可一次登记多种商品的入库、领用出库、报损；老板可登记盘点调整。
- 默认提供 5 行，可继续增加 5 行；支持按商品名称/分类/编码搜索、复制行、清空行。
- 每行可填写独立数量和备注；空行自动忽略；数量校验；重复商品提醒合并。
- 点击一次提交，批量写入库存流水；每个商品仍生成独立流水，记录当前登录用户和时间。
- 提交失败会显示数据库错误；成功后刷新库存及流水。

## 部署
1. 将本项目文件更新到 GitHub 仓库 `czh1137295133-del/zhisuo-inventory` 的 `main` 分支。
2. GitHub 仓库 Settings → Secrets and variables → Actions，设置 `VITE_SUPABASE_URL` 和 `VITE_SUPABASE_ANON_KEY`。
3. Settings → Pages → Source 选择 GitHub Actions。
4. Actions 自动执行 `.github/workflows/deploy.yml`，成功后访问：
   `https://czh1137295133-del.github.io/zhisuo-inventory/`

## 安全
- `.env.local` 不包含在本压缩包中，也不应上传到 GitHub。
- 只在前端使用 Supabase Publishable/anon key；绝不可将 service_role/secret key 放入前端。
- 库存流水写入依赖 Supabase `authenticated` 对 `inventory_transactions` 的 INSERT 表权限和 RLS 策略。需确保当前项目已配置该权限。

## 现有数据
本次只修改前端功能，不修改数据库表结构，不清空商品、账号或历史流水。

## 本次商品分类、单位与备注升级

部署前请先在 Supabase SQL Editor 执行 `supabase/migration_inventory_categories_notes_units.sql`。该脚本会新增商品备注字段、调整指定商品单位、将肉末归入半成品并补齐其他半成品档案。然后将本项目源码更新到 GitHub 仓库并等待 GitHub Actions 部署完成。

商品档案页面支持按分类筛选，包含“半成品”；档案表格展示商品编码、商品名称、分类、当前库存和备注，不再单独显示标准单位列。库存数量仍会附带商品单位。
