-- 汁所库存管理系统：新增商品功能、库存阈值及厚椰乳初始库存设置
-- 在 Supabase Dashboard -> SQL Editor 中以管理员身份执行一次。

ALTER TABLE public.products
ADD COLUMN IF NOT EXISTS stock_threshold numeric(14,4) NOT NULL DEFAULT 0;

-- 厚椰乳：单位瓶，库存阈值3。
-- 若商品已存在则更新单位和阈值；若不存在则新增到饮品类原材料。
DO $$
DECLARE
  v_code text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.products WHERE name = '厚椰乳') THEN
    SELECT 'ZS-COCO-' || lpad(n::text, 3, '0') INTO v_code
    FROM generate_series(1,999) AS n
    WHERE NOT EXISTS (SELECT 1 FROM public.products WHERE code = 'ZS-COCO-' || lpad(n::text, 3, '0'))
    ORDER BY n LIMIT 1;
    IF v_code IS NULL THEN RAISE EXCEPTION '没有可用的厚椰乳商品编码'; END IF;
    INSERT INTO public.products (code, name, category, unit, stock_threshold, is_active)
    VALUES (v_code, '厚椰乳', '饮品类原材料', '瓶', 3, true);
  END IF;
END $$;

UPDATE public.products
SET unit = '瓶', stock_threshold = 3, is_active = true, updated_at = now()
WHERE name = '厚椰乳';

-- 将厚椰乳当前账面库存调整为4瓶：只补记差额，不重复累加库存。
-- 账面余额按现有流水规则计算；若余额大于4，登记出库差额；若小于4，登记入库差额。
DO $$
DECLARE
  v_product_id uuid;
  v_balance numeric(14,4);
  v_delta numeric(14,4);
  v_owner_id uuid := '36dba7d4-c2af-4dcf-b995-5b73c52929d7';
BEGIN
  SELECT id INTO v_product_id FROM public.products WHERE name = '厚椰乳' ORDER BY created_at LIMIT 1;
  IF v_product_id IS NULL THEN
    RAISE EXCEPTION '未能创建或找到厚椰乳商品';
  END IF;

  SELECT COALESCE(SUM(CASE WHEN type IN ('out','waste') THEN -quantity ELSE quantity END), 0)
  INTO v_balance
  FROM public.inventory_transactions WHERE product_id = v_product_id;

  v_delta := 4 - v_balance;
  IF v_delta > 0 THEN
    INSERT INTO public.inventory_transactions(product_id, type, quantity, note, created_by)
    VALUES (v_product_id, 'in', v_delta, NULL, v_owner_id);
  ELSIF v_delta < 0 THEN
    INSERT INTO public.inventory_transactions(product_id, type, quantity, note, created_by)
    VALUES (v_product_id, 'out', abs(v_delta), NULL, v_owner_id);
  END IF;
END $$;

-- 核验商品单位、库存阈值和库存余额。
SELECT p.code, p.name, p.category, p.unit, p.stock_threshold,
       COALESCE(SUM(CASE WHEN t.type IN ('out','waste') THEN -t.quantity ELSE t.quantity END),0) AS current_stock
FROM public.products p
LEFT JOIN public.inventory_transactions t ON t.product_id = p.id
WHERE p.name = '厚椰乳'
GROUP BY p.id, p.code, p.name, p.category, p.unit, p.stock_threshold;
