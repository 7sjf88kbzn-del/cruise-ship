CREATE TABLE IF NOT EXISTS confirmation_template (
  id BIGSERIAL PRIMARY KEY,
  code VARCHAR(40) NOT NULL UNIQUE,
  name VARCHAR(80) NOT NULL,
  document_type VARCHAR(40) NOT NULL DEFAULT 'quota_request_confirmation',
  renderer_type VARCHAR(60) NOT NULL DEFAULT 'quota_request_excel_like_v1',
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  description TEXT,
  config_json JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT confirmation_template_document_type_check CHECK (
    document_type IN ('quota_request_confirmation')
  ),
  CONSTRAINT confirmation_template_renderer_type_check CHECK (
    renderer_type IN ('quota_request_excel_like_v1')
  ),
  CONSTRAINT confirmation_template_status_check CHECK (
    status IN ('active', 'disabled')
  )
);

CREATE TABLE IF NOT EXISTS confirmation_template_assignment (
  id BIGSERIAL PRIMARY KEY,
  template_id BIGINT NOT NULL REFERENCES confirmation_template(id) ON DELETE CASCADE,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  enabled BOOLEAN NOT NULL DEFAULT TRUE,
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT confirmation_template_assignment_unique UNIQUE (template_id, primary_dealer_id)
);

CREATE INDEX IF NOT EXISTS idx_confirmation_template_document_type
  ON confirmation_template (document_type, status, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_confirmation_template_assignment_primary_dealer
  ON confirmation_template_assignment (primary_dealer_id, is_default DESC, sort_order ASC);

CREATE INDEX IF NOT EXISTS idx_confirmation_template_assignment_template
  ON confirmation_template_assignment (template_id);

ALTER TABLE IF EXISTS quota_request_confirmation_document
  ADD COLUMN IF NOT EXISTS template_id BIGINT REFERENCES confirmation_template(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS template_name_snapshot TEXT,
  ADD COLUMN IF NOT EXISTS template_config_snapshot JSONB;

CREATE INDEX IF NOT EXISTS idx_quota_request_confirmation_document_template_id
  ON quota_request_confirmation_document (template_id);

INSERT INTO confirmation_template (
  code,
  name,
  document_type,
  renderer_type,
  status,
  description,
  config_json,
  created_at,
  updated_at
)
SELECT
  'zhefeng_v1',
  '浙风确认单模板',
  'quota_request_confirmation',
  'quota_request_excel_like_v1',
  'active',
  '额度申请确认单默认模板（浙风样式）',
  jsonb_build_object(
    'documentTitle', '浙风假期确认件',
    'documentSubtitle', '邮 轮 确 认 单（{date}制单）',
    'fixedNoticeLineOne', '1.出行游客需保证身体健康，适宜参加邮轮旅游。无疾病史。',
    'fixedNoticeLineTwo', '2.70岁以上老人需要有55周岁以下直系亲属陪同，并附上近半年内三甲医院健康体检报告及签署《高龄免责书》。',
    'fixedNoticeLineThree', '3.孕妇、不满6个月婴儿，因接待能力有限，暂不接待，敬请谅解。'
  ),
  NOW(),
  NOW()
WHERE NOT EXISTS (
  SELECT 1
  FROM confirmation_template
  WHERE code = 'zhefeng_v1'
);

UPDATE quota_request_confirmation_document d
SET
  template_id = t.id,
  template_key = t.code,
  template_name_snapshot = COALESCE(d.template_name_snapshot, t.name),
  template_config_snapshot = COALESCE(d.template_config_snapshot, t.config_json)
FROM confirmation_template t
WHERE t.code = 'zhefeng_v1'
  AND (
    d.template_id IS NULL
    OR d.template_key = 'quota_request_confirmation_v1'
    OR d.template_key = t.code
  );
