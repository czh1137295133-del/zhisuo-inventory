# 汁所库存管理系统（GitHub Pages 部署版）

本项目使用 React + TypeScript + Vite + Supabase，静态前端部署到 GitHub Pages，**不使用 Vercel**。

## 一、部署前准备

- GitHub 仓库：`https://github.com/czh1137295133-del/zhisuo-inventory`
- 目标分支：`main`
- GitHub Pages 地址（部署成功后）：`https://czh1137295133-del.github.io/zhisuo-inventory/`
- Supabase 项目沿用现有项目，不需要新建。

## 二、把代码上传到 GitHub

将本项目全部文件上传到仓库根目录，保留 `.github/workflows/deploy.yml`。不要上传 `.env.local`、`node_modules` 或 `dist`。

## 三、配置 GitHub Actions Secrets

进入 GitHub 仓库：Settings → Secrets and variables → Actions → New repository secret，新增：

| Secret 名称 | 内容 |
|---|---|
| `VITE_SUPABASE_URL` | 现有 Supabase 项目的 Project URL |
| `VITE_SUPABASE_ANON_KEY` | 现有 Supabase 项目的 Publishable key（旧项目可能显示 anon public key） |

不要填写 `service_role` 或 Secret key。前端只能使用 publishable/anon public key，数据库必须正确配置 RLS。

## 四、开启 GitHub Pages

进入仓库 Settings → Pages，在 Build and deployment 的 Source 中选择 **GitHub Actions**。

## 五、触发部署并查看网址

将代码推送到 `main` 分支后，进入仓库 Actions，等待 `Deploy to GitHub Pages` 工作流全部变绿。成功后访问：

`https://czh1137295133-del.github.io/zhisuo-inventory/`

以后每次更新并推送到 `main`，GitHub Actions 都会自动重新部署。

## 六、Supabase 登录回调配置

进入 Supabase Dashboard → Authentication → URL Configuration：

- Site URL：`https://czh1137295133-del.github.io`
- Redirect URLs：添加 `https://czh1137295133-del.github.io/zhisuo-inventory/`

如果登录用户使用邮箱密码直接登录且没有启用邮箱确认，通常不会跳转到回调地址；仍建议配置以支持后续确认邮件和密码恢复。

## 七、首次上线验收

1. 分别用老板和员工账号登录。
2. 检查商品档案是否显示（项目内置 93 项商品主数据）。
3. 先实际盘点并确认期初库存；旧库存余额不会自动从旧表导入。
4. 测试入库、出库、报损，检查库存余额和流水是否更新。
5. 检查员工不能执行老板专属的库存调整。
6. 刷新页面、退出再登录，确认数据仍然存在。

## 安全提醒

- `.env.local` 只用于本地开发，已在 `.gitignore` 中排除；不要提交。
- 不要把 Supabase `service_role` / Secret key 放进前端、GitHub 文件或 Actions secrets 供前端使用。
- 员工测试密码较弱，正式使用前请更换为强密码。

## 当前功能范围

当前版本包含商品档案、库存流水、实时余额汇总、基础登录与角色表，以及入库、出库、报损和调整登记。盘点审核、采购单、加工转换、批次保质期、自动采购预警等尚未实现，不能将其视为已具备的功能。
