-- 汁所库存系统：商品分类、单位和备注字段升级
-- 在 Supabase Dashboard -> SQL Editor 中执行一次。

-- 1. 商品档案新增备注字段
ALTER TABLE public.products
ADD COLUMN IF NOT EXISTS notes text;

-- 2. 修正指定商品单位
UPDATE public.products SET unit = '袋' WHERE name = '乇乇肉（带皮鸡腿肉）';
UPDATE public.products SET unit = '个' WHERE name = '鸡架';
UPDATE public.products SET unit = '袋' WHERE name = '蟹味棒';
UPDATE public.products SET unit = '盒' WHERE name = '白玉菇';
UPDATE public.products SET unit = '盒' WHERE name = '蟹味菇';
UPDATE public.products SET unit = '袋' WHERE name = '金针菇';

-- 3. 将现有肉末原料档案归入半成品，并统一显示名称
UPDATE public.products
SET name = '肉末', category = '半成品'
WHERE name = '肉沫（猪肉5:牛肉3）';

-- 如果现有系统中已存在肉末（但分类不是半成品），只调整分类，不重复新增。
UPDATE public.products SET category = '半成品' WHERE name = '肉末';

-- 4. 新增其余半成品档案（仅在商品不存在时新增）
INSERT INTO public.products (code, name, category, unit, is_active)
SELECT 'ZS-HALF-001', '汉堡肉饼', '半成品', '个', true
WHERE NOT EXISTS (SELECT 1 FROM public.products WHERE name = '汉堡肉饼');

INSERT INTO public.products (code, name, category, unit, is_active)
SELECT 'ZS-HALF-002', '腌制猪里脊', '半成品', 'kg', true
WHERE NOT EXISTS (SELECT 1 FROM public.products WHERE name = '腌制猪里脊');

INSERT INTO public.products (code, name, category, unit, is_active)
SELECT 'ZS-HALF-003', '腌制去皮鸡腿肉', '半成品', 'kg', true
WHERE NOT EXISTS (SELECT 1 FROM public.products WHERE name = '腌制去皮鸡腿肉');

-- 5. 检查变更结果
SELECT code, name, category, unit, notes
FROM public.products
WHERE name IN ('乇乇肉（带皮鸡腿肉）','鸡架','蟹味棒','白玉菇','蟹味菇','金针菇','肉末','汉堡肉饼','腌制猪里脊','腌制去皮鸡腿肉')
ORDER BY category, name;
