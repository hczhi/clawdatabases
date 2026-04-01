# SQLite Schema - 装修管理系统数据库

**创建时间**: 2026-03-30  
**数据库类型**: SQLite（轻量级，无需独立服务）  
**用途**: 房屋装修全周期管理

---

## 核心表结构

### 1. 报价对比表 `quotes`
```sql
CREATE TABLE quotes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    vendor_id INTEGER NOT NULL,                     -- 关联供应商
    category_id INTEGER NOT NULL,                   -- 关联费用分类
    design_concept_id INTEGER,                      -- 关联设计方案
    
    -- 报价内容
    project_name TEXT NOT NULL,                     -- 项目名称/品类
    description TEXT,                               -- 方案描述
    amount DECIMAL(12,2) NOT NULL,                  -- 报价金额
    currency TEXT DEFAULT 'CNY',                    -- 货币单位
    
    -- 状态追踪
    status TEXT CHECK(status IN ('pending', 'selected', 'rejected')) DEFAULT 'pending',
    priority TEXT CHECK(priority IN ('high', 'medium', 'low')) DEFAULT 'medium',
    
    -- 有效期
    validity_start DATE,
    validity_end DATE,
    
    -- 时间记录
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 备注
    notes TEXT,
    
    -- 外键
    FOREIGN KEY(vendor_id) REFERENCES vendors(id),
    FOREIGN KEY(category_id) REFERENCES expense_categories(id),
    FOREIGN KEY(design_concept_id) REFERENCES design_concepts(id)
);
```

### 2. 费用清单表 `expenses`
```sql
CREATE TABLE expenses (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    category_id INTEGER NOT NULL,                   -- 费用分类
    quote_id INTEGER,                               -- 关联报价单
    title TEXT NOT NULL,                            -- 支付内容标题
    amount DECIMAL(12,2) NOT NULL,                  -- 支付金额
    
    -- 支付信息
    payment_method TEXT CHECK(payment_method IN ('cash', 'bank_transfer', 'wechat', 'alipay', 'credit_card', 'other')),
    payer_names TEXT,                               -- 多个支付人用逗号分隔
    payment_date DATE NOT NULL,                     -- 支付日期
    receipt_file_path TEXT,                         -- 合同/票据文件路径
    
    -- 供应商信息
    vendor_id INTEGER,                              -- 关联供应商
    
    -- 报销追踪
    reimbursement_status TEXT CHECK(reimbursement_status IN ('not_required', 'paid_in_full', 'partial', 'pending')) DEFAULT 'not_required',
    reimbursed_amount DECIMAL(12,2) DEFAULT 0,
    
    -- 状态
    status TEXT CHECK(status IN ('planned', 'paid', 'refunded')) DEFAULT 'planned',
    
    -- 时间
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 备注
    tags TEXT,                                      -- 标签列表用逗号分隔
    notes TEXT,
    
    -- 外键
    FOREIGN KEY(category_id) REFERENCES expense_categories(id),
    FOREIGN KEY(quote_id) REFERENCES quotes(id),
    FOREIGN KEY(vendor_id) REFERENCES vendors(id)
);
```

### 3. 设计方案表 `design_concepts`
```sql
CREATE TABLE design_concepts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    title TEXT NOT NULL,
    description TEXT,
    
    -- 风格分类
    style TEXT,                                     -- 风格名称（现代/北欧/日式等）
    category TEXT,                                  -- 类别（客厅/卧室/整体等）
    source_type TEXT CHECK(source_type IN ('xiaohongshu', 'haozhu', 'instagram', 'pinterest', 'other']),  -- 来源平台
    
    -- 内容资源
    image_urls TEXT,                                -- 图片 URL 数组，JSON 格式或逗号分隔
    reference_link TEXT,                            -- 原始链接
    
    -- 预算范围
    budget_min DECIMAL(12,2),                       -- 最低预算
    budget_max DECIMAL(12,2),                       -- 最高预算
    
    -- 优先级和匹配
    priority TEXT CHECK(priority IN ('high', 'medium', 'low')) DEFAULT 'medium',
    matched_spaces TEXT,                            -- 适合的空间列表（逗号分隔）
    
    -- 时间
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 备注
    tags TEXT,
    notes TEXT,
    
    -- 索引
    INDEX idx_style (style),
    INDEX idx_category (category)
);
```

### 4. 购买计划表 `purchase_plans`
```sql
CREATE TABLE purchase_plans (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    item_name TEXT NOT NULL,                        -- 物品名称
    category_id INTEGER NOT NULL,                   -- 分类 ID
    
    -- 预算和价格
    estimated_budget DECIMAL(12,2),                 -- 预算金额
    actual_price DECIMAL(12,2),                     -- 实际购买价
    
    -- 时间和安装
    estimated_purchase_date DATE,                   -- 预计购买时间
    purchased_date DATE,                            -- 实际购买日期
    installation_required BOOLEAN DEFAULT 0,        -- 是否需要安装
    scheduled_installation_date DATE,               -- 预约安装时间
    
    -- 状态追踪
    status TEXT CHECK(status IN ('todo', 'in_progress', 'purchased', 'delivered', 'installed', 'cancelled')) DEFAULT 'todo',
    
    -- 供应商
    vendor_id INTEGER,                              -- 购买渠道/供应商
    
    -- 时间
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 备注
    tags TEXT,
    notes TEXT,
    
    -- 外键和索引
    FOREIGN KEY(category_id) REFERENCES expense_categories(id),
    FOREIGN KEY(vendor_id) REFERENCES vendors(id),
    INDEX idx_status (status)
);
```

### 5. 装修结果表 `renovation_results`
```sql
CREATE TABLE renovation_results (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    title TEXT NOT NULL,
    space_name TEXT NOT NULL,                       -- 装修区域/房间名
    task_id INTEGER,                                -- 关联的进度任务
    
    -- 照片视频
    photo_before_url TEXT,                          -- 改造前照片
    photo_after_url TEXT,                           -- 改造后照片
    video_url TEXT,                                 -- 视频链接
    
    -- 评分系统
    overall_rating INTEGER CHECK(overall_rating BETWEEN 1 AND 10),   -- 综合评分
    quality_rating INTEGER CHECK(quality_rating BETWEEN 1 AND 10),   -- 工艺评分
    material_rating INTEGER CHECK(material_rating BETWEEN 1 AND 10), -- 材料评分
    aesthetics_rating INTEGER CHECK(aesthetics_rating BETWEEN 1 AND 10), -- 美观度评分
    
    -- 心得和经验
    experience_notes TEXT,                          -- 整体心得
    lessons_learned TEXT,                           -- 经验教训专门字段
    
    -- 时间
    completed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    recorded_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 备注
    tags TEXT,
    notes TEXT,
    
    -- 外键和索引
    FOREIGN KEY(task_id) REFERENCES renovation_timeline(id),
    INDEX idx_space (space_name)
);
```

### 6. 日程记录表 `renovation_timeline`
```sql
CREATE TABLE renovation_timeline (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    title TEXT NOT NULL,                            -- 事件名称
    phase TEXT NOT NULL,                            -- 阶段（拆改/水电/泥木/油漆/安装/保洁等）
    milestone_type TEXT CHECK(milestone_type IN ('key_milestone', 'routine_task', 'reminder', 'milestone_check')) DEFAULT 'routine_task',
    
    -- 时间节点
    planned_start DATE NOT NULL,                    -- 计划开始日期
    planned_end DATE NOT NULL,                      -- 计划结束日期
    actual_start DATE,                              -- 实际开始日期
    actual_end DATE,                                -- 实际结束日期
    
    -- 状态追踪
    status TEXT CHECK(status IN ('not_started', 'in_progress', 'completed', 'delayed', 'cancelled')) DEFAULT 'not_started',
    progress_percent INTEGER CHECK(progress_percent BETWEEN 0 AND 100) DEFAULT 0,
    
    -- 责任方
    responsible_party TEXT,                         -- 负责方（装修公司/自己/供应商）
    vendor_id INTEGER,                              -- 关联供应商
    
    -- 关联信息
    related_order_ids TEXT,                         -- 关联的采购订单 ID（逗号分隔）
    
    -- 质量验收
    quality_check_passed BOOLEAN DEFAULT 0,         -- 是否通过验收
    inspection_notes TEXT,                          -- 验收备注
    
    -- 现场记录
    photo_url TEXT,                                 -- 现场照片
    progress_notes TEXT,                            -- 进度记录和问题说明
    
    -- 时间
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 备注
    tags TEXT,
    notes TEXT,
    
    -- 索引
    INDEX idx_phase (phase),
    INDEX idx_status (status),
    INDEX idx_planned_dates (planned_start, planned_end)
);
```

### 7. 空间规划表 `space_planning`
```sql
CREATE TABLE space_planning (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    room_name TEXT NOT NULL UNIQUE,                 -- 房间名（唯一）
    area DECIMAL(8,2),                              -- 面积（平方米）
    
    -- 户型信息
    original_plan TEXT,                             -- 原户型描述
    final_design_id INTEGER,                        -- 最终设计方案引用
    
    -- 优先级
    priority_level INTEGER CHECK(priority_level BETWEEN 1 AND 5) DEFAULT 3,  -- 1 最高，5 最低
    
    -- 时间
    planned_start DATE,                             -- 计划开始日期
    planned_end DATE,                               -- 计划结束日期
    actual_start DATE,                              -- 实际开始日期
    actual_end DATE,                                -- 实际完成日期
    
    -- 备注
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    
    -- 外键
    FOREIGN KEY(final_design_id) REFERENCES design_concepts(id)
);
```

### 8. 提醒事项表 `reminders`
```sql
CREATE TABLE reminders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    title TEXT NOT NULL,                            -- 提醒事项名称
    reminder_type TEXT CHECK(reminder_type IN ('payment', 'delivery', 'inspection', 'appointment', 'custom')),  -- 类别
    
    -- 时间节点
    due_date DATE NOT NULL,                         -- 截止日期
    reminder_date DATE NOT NULL,                    -- 提前提醒时间
    notified_date DATE,                             -- 已提醒时间
    completed_date DATE,                            -- 已完成时间
    
    -- 状态
    status TEXT CHECK(status IN ('pending', 'notified', 'completed', 'cancelled')) DEFAULT 'pending',
    
    -- 关联实体
    entity_type TEXT,                               -- 关联的表类型（quote/expense/purchase/timeline 等）
    entity_id INTEGER,                              -- 关联的表 ID
    
    -- 通知方式
    notification_sent BOOLEAN DEFAULT 0,            -- 是否已发送通知
    
    -- 备注
    notes TEXT,
    
    -- 时间
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 索引
    INDEX idx_due_date (due_date),
    INDEX idx_status (status)
);
```

### 9. 供应商表 `vendors`
```sql
CREATE TABLE vendors (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    name TEXT NOT NULL,
    type TEXT CHECK(type IN ('designer', 'contractor', 'material_supplier', 'appliance_store', 'installer', 'other')),
    
    -- 联系信息
    contact_person TEXT,
    phone TEXT,
    email TEXT,
    address TEXT,
    
    -- 业务概况
    company_name TEXT,                              -- 公司名称
    business_license TEXT,                          -- 营业执照号
    quote_summary TEXT,                             -- 报价汇总（文字描述）
    
    -- 评价系统
    rating DECIMAL(3,2) CHECK(rating BETWEEN 0 AND 5),  -- 综合评价
    review_count INTEGER DEFAULT 0,                 -- 评价数量
    
    -- 状态
    status TEXT CHECK(status IN ('active', 'inactive', 'blacklisted')) DEFAULT 'active',
    
    -- 时间
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 备注
    notes TEXT,
    
    -- 索引
    INDEX idx_type (type),
    INDEX idx_status (status)
);
```

### 10. 费用分类表 `expense_categories`
```sql
CREATE TABLE expense_categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    
    -- 基本信息
    name TEXT NOT NULL,
    parent_id INTEGER,                              -- 父分类 ID（支持多级）
    
    -- 层级
    level INTEGER DEFAULT 1,                        -- 层级深度
    path TEXT,                                      -- 层级路径（如"/1/5/12/"）
    
    -- 排序和颜色
    sort_order INTEGER DEFAULT 0,
    color_code TEXT,                                -- 前端展示的色码
    
    -- 时间
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- 备注
    notes TEXT,
    
    -- 自关联和外键
    FOREIGN KEY(parent_id) REFERENCES expense_categories(id),
    
    -- 索引
    INDEX idx_parent (parent_id)
);
```

---

## 视图 Views（辅助查询）

### 预算执行总览视图
```sql
CREATE VIEW expense_overview AS
SELECT 
    ec.name as category,
    COUNT(e.id) as total_expenses,
    SUM(e.amount) as total_amount,
    AVG(e.amount) as avg_amount,
    MAX(e.payment_date) as last_payment_date
FROM expenses e
JOIN expense_categories ec ON e.category_id = ec.id
WHERE e.status = 'paid'
GROUP BY ec.id;
```

### 项目进度概览视图
```sql
CREATE VIEW timeline_summary AS
SELECT 
    phase,
    COUNT(*) as total_tasks,
    SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) as completed_tasks,
    SUM(CASE WHEN status = 'in_progress' THEN 1 ELSE 0 END) as in_progress_tasks,
    ROUND(100.0 * SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) / COUNT(*), 2) as completion_rate
FROM renovation_timeline
GROUP BY phase;
```

### 超支分析视图
```sql
CREATE VIEW budget_breakeven_analysis AS
SELECT 
    p.item_name,
    p.estimated_budget,
    COALESCE(p.actual_price, 0) as actual_price,
    COALESCE(p.actual_price, 0) - p.estimated_budget as over_under_budget,
    CASE 
        WHEN COALESCE(p.actual_price, 0) > p.estimated_budget THEN '超支'
        WHEN COALESCE(p.actual_price, 0) < p.estimated_budget THEN '节省'
        ELSE '持平'
    END as status_text
FROM purchase_plans p
WHERE p.purchased_price IS NOT NULL;
```

---

## 索引优化建议

```sql
-- 常用查询字段建索引
CREATE INDEX idx_quotes_status ON quotes(status);
CREATE INDEX idx_quotes_validity ON quotes(validity_end);
CREATE INDEX idx_expenses_date ON expenses(payment_date);
CREATE INDEX idx_expenses_vendor ON expenses(vendor_id);
CREATE INDEX idx_timeline_phase_status ON renovation_timeline(phase, status);
CREATE INDEX idx_reminders_due ON reminders(due_date, status);
CREATE INDEX idx_purchase_status ON purchase_plans(status);
```

---

## 数据录入示例

```sql
-- 插入顶级费用分类
INSERT INTO expense_categories (name, level, sort_order) VALUES
('硬装', 1, 1),
('软装', 1, 2),
('设备', 1, 3),
('家电', 1, 4);

-- 插入子分类
INSERT INTO expense_categories (name, parent_id, level, sort_order) VALUES
('拆改工程', 1, 2, 1),
('水电工程', 1, 2, 2),
('泥瓦工程', 1, 2, 3),
('木工工程', 1, 2, 4),
('家具', 2, 2, 1),
('灯具', 2, 2, 2),
('智能门锁', 3, 2, 1),
('空调', 3, 2, 2);
```

---

*此 schema 为装修管理系统核心数据库架构，可根据实际需求调整字段和关系*
