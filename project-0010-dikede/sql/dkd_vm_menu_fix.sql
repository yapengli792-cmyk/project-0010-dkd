-- 设备管理菜单配置（基于生成器 SQL，适配现有菜单，避免重复插入）
use dkd;

-- 1. 更新现有子菜单（2028 设备管理 / 2029 设备类型管理）
UPDATE sys_menu SET path='vm', component='manage/vm/index', perms='manage:vm:list', status='0', visible='0' WHERE menu_id=2028;
UPDATE sys_menu SET path='vmtype', component='manage/vmtype/index', perms='manage:vmtype:list', status='0', visible='0' WHERE menu_id=2029;

-- 2. 清掉可能残留的按钮权限，再按生成器 SQL 插入
DELETE FROM sys_menu WHERE perms IN ('manage:vm:query','manage:vm:add','manage:vm:edit','manage:vm:remove','manage:vm:export','manage:vmtype:query','manage:vmtype:add','manage:vmtype:edit','manage:vmtype:remove','manage:vmtype:export');
DELETE FROM sys_role_menu WHERE menu_id IN (SELECT menu_id FROM sys_menu WHERE perms LIKE 'manage:vm:%' OR perms LIKE 'manage:vmtype:%');

-- 设备管理按钮
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark) VALUES
('设备管理查询', 2028, '1', '#', '', 1, 0, 'F', '0', '0', 'manage:vm:query', '#', 'admin', sysdate(), '', null, ''),
('设备管理新增', 2028, '2', '#', '', 1, 0, 'F', '0', '0', 'manage:vm:add', '#', 'admin', sysdate(), '', null, ''),
('设备管理修改', 2028, '3', '#', '', 1, 0, 'F', '0', '0', 'manage:vm:edit', '#', 'admin', sysdate(), '', null, ''),
('设备管理删除', 2028, '4', '#', '', 1, 0, 'F', '0', '0', 'manage:vm:remove', '#', 'admin', sysdate(), '', null, ''),
('设备管理导出', 2028, '5', '#', '', 1, 0, 'F', '0', '0', 'manage:vm:export', '#', 'admin', sysdate(), '', null, '');

-- 设备类型管理按钮
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark) VALUES
('设备类型管理查询', 2029, '1', '#', '', 1, 0, 'F', '0', '0', 'manage:vmtype:query', '#', 'admin', sysdate(), '', null, ''),
('设备类型管理新增', 2029, '2', '#', '', 1, 0, 'F', '0', '0', 'manage:vmtype:add', '#', 'admin', sysdate(), '', null, ''),
('设备类型管理修改', 2029, '3', '#', '', 1, 0, 'F', '0', '0', 'manage:vmtype:edit', '#', 'admin', sysdate(), '', null, ''),
('设备类型管理删除', 2029, '4', '#', '', 1, 0, 'F', '0', '0', 'manage:vmtype:remove', '#', 'admin', sysdate(), '', null, ''),
('设备类型管理导出', 2029, '5', '#', '', 1, 0, 'F', '0', '0', 'manage:vmtype:export', '#', 'admin', sysdate(), '', null, '');

-- 3. 给 common 角色补授权
SET @roleId = (SELECT role_id FROM sys_role WHERE role_key='common');
INSERT IGNORE INTO sys_role_menu (role_id, menu_id)
SELECT @roleId, menu_id FROM sys_menu WHERE perms LIKE 'manage:vm:%' OR perms LIKE 'manage:vmtype:%' OR menu_id IN (2027, 2028, 2029);
