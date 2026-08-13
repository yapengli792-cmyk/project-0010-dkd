-- =====================================================
-- 帝可得（dkd）人员管理（5.1-5.3）脚本
-- 内容：角色表、员工表 + 测试数据、员工状态字典、人员管理菜单
-- 日期：2026-08-12
-- =====================================================

-- 1. 角色表
CREATE TABLE IF NOT EXISTS tb_role (
    id          int auto_increment comment '角色id' primary key,
    role_name   varchar(64)  not null comment '角色名称',
    role_code   varchar(64)  not null comment '角色编码',
    create_time timestamp default CURRENT_TIMESTAMP null comment '创建时间',
    update_time timestamp default CURRENT_TIMESTAMP null on update CURRENT_TIMESTAMP comment '修改时间',
    create_by   varchar(64)  null comment '创建人',
    update_by   varchar(64)  null comment '修改人',
    remark      text         null comment '备注'
) comment '角色表';

-- 2. 员工表
CREATE TABLE IF NOT EXISTS tb_emp (
    id          int auto_increment comment '主键' primary key,
    user_name   varchar(64)  not null comment '人员名称',
    mobile      varchar(15)  null comment '联系电话',
    status      char(1)      default '1' null comment '状态（1启用、0停用）',
    region_id   int          null comment '区域ID',
    region_name varchar(64)  null comment '区域名称（冗余）',
    role_id     int          null comment '角色ID',
    role_name   varchar(64)  null comment '角色名称（冗余）',
    role_code   varchar(64)  null comment '角色编码（冗余）',
    create_time timestamp default CURRENT_TIMESTAMP null comment '创建时间',
    update_time timestamp default CURRENT_TIMESTAMP null on update CURRENT_TIMESTAMP comment '修改时间',
    create_by   varchar(64)  null comment '创建人',
    update_by   varchar(64)  null comment '修改人',
    remark      text         null comment '备注'
) comment '员工表';

-- 3. 测试数据
INSERT INTO tb_role (id, role_name, role_code) VALUES
    (1, '运维人员', 'operator'),
    (2, '运营人员', 'operation');

INSERT INTO tb_emp (user_name, mobile, status, region_id, region_name, role_id, role_name, role_code) VALUES
    ('张三', '13800000001', '1', 1, '北京市朝阳区', 1, '运维人员', 'operator'),
    ('李四', '13800000002', '1', 2, '北京市海淀区', 2, '运营人员', 'operation');

-- 4. 员工状态字典（1启用、0停用）
INSERT INTO sys_dict_type (dict_name, dict_type, status, create_by, create_time, remark) VALUES
    ('员工状态', 'emp_status', '0', 'admin', sysdate(), '员工状态字典');

SET @empStatusTypeId = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'emp_status');

INSERT INTO sys_dict_data (dict_sort, dict_label, dict_value, dict_type, css_class, list_class, status, create_by, create_time, remark) VALUES
    (1, '启用', '1', 'emp_status', '', 'success', '0', 'admin', sysdate(), ''),
    (0, '停用', '0', 'emp_status', '', 'danger',  '0', 'admin', sysdate(), '');

-- 5. 人员管理菜单（目录 + 员工管理 + 按钮）
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('人员管理', 0, '3', 'emp', NULL, 1, 0, 'M', '0', '0', NULL, 'peoples', 'admin', sysdate(), '', null, '人员管理目录');

SET @empParentId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('人员管理', @empParentId, '1', 'emp', 'manage/emp/index', 1, 0, 'C', '0', '0', 'manage:emp:list', 'peoples', 'admin', sysdate(), '', null, '人员管理菜单');

SET @empMenuId = LAST_INSERT_ID();

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark) VALUES
    ('人员管理查询', @empMenuId, '1', '#', '', 1, 0, 'F', '0', '0', 'manage:emp:query',   '#', 'admin', sysdate(), '', null, ''),
    ('人员管理新增', @empMenuId, '2', '#', '', 1, 0, 'F', '0', '0', 'manage:emp:add',     '#', 'admin', sysdate(), '', null, ''),
    ('人员管理修改', @empMenuId, '3', '#', '', 1, 0, 'F', '0', '0', 'manage:emp:edit',    '#', 'admin', sysdate(), '', null, ''),
    ('人员管理删除', @empMenuId, '4', '#', '', 1, 0, 'F', '0', '0', 'manage:emp:remove',  '#', 'admin', sysdate(), '', null, ''),
    ('人员管理导出', @empMenuId, '5', '#', '', 1, 0, 'F', '0', '0', 'manage:emp:export',  '#', 'admin', sysdate(), '', null, '');
