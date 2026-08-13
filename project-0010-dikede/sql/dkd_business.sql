-- =====================================================
-- 帝可得（dkd）业务表脚本
-- 内容：设备型号表、策略表、设备表 + 测试数据
--       tb_node 外键级联改为限制删除（4.8 数据完整性）
-- 日期：2026-08-12
-- =====================================================

-- 1. 设备型号表（最小结构，后续设备管理模块扩展）
CREATE TABLE IF NOT EXISTS tb_vm_type (
    id     int auto_increment comment '主键' primary key,
    name   varchar(50) null comment '型号名称'
) comment '设备型号表';

-- 2. 策略表（最小结构，后续策略模块扩展）
CREATE TABLE IF NOT EXISTS tb_policy (
    policy_id bigint auto_increment comment '策略id' primary key,
    name      varchar(50) null comment '策略名称'
) comment '策略表';

-- 3. 设备表
CREATE TABLE IF NOT EXISTS tb_vending_machine (
    id                   bigint auto_increment comment '主键' primary key,
    inner_code           varchar(15) default '000'                null comment '设备编号',
    channel_max_capacity int                                      null comment '设备容量',
    node_id              int                                      not null comment '点位Id',
    addr                 varchar(100)                             null comment '详细地址',
    last_supply_time     datetime    default '2000-01-01 00:00:00' not null comment '上次补货时间',
    business_type        int                                      not null comment '商圈类型',
    region_id            int                                      not null comment '区域Id',
    partner_id           int                                      not null comment '合作商Id',
    vm_type_id           int         default 0                    not null comment '设备型号',
    vm_status            int         default 0                    not null comment '设备状态，0:未投放;1-运营;3-撤机',
    running_status       varchar(100)                             null comment '运行状态',
    longitudes           double      default 0                    null comment '经度',
    latitude             double      default 0                    null comment '维度',
    client_id            varchar(50)                              null comment '客户端连接Id,做emq认证用',
    policy_id            bigint                                   null comment '策略id',
    create_time          timestamp   default CURRENT_TIMESTAMP    not null comment '创建时间',
    update_time          timestamp   default CURRENT_TIMESTAMP    null comment '修改时间',
    constraint vendingmachine_VmId_uindex unique (inner_code),
    constraint tb_vending_machine_ibfk_1 foreign key (vm_type_id) references tb_vm_type (id),
    constraint tb_vending_machine_ibfk_2 foreign key (node_id) references tb_node (id),
    constraint tb_vending_machine_ibfk_3 foreign key (policy_id) references tb_policy (policy_id)
) comment '设备表';

-- 4. 设备测试数据（点位1：三里屯2台；点位2：五道口1台）
INSERT INTO tb_vm_type (id, name) VALUES (1, '标准售货机'), (2, '大容量售货机');
INSERT INTO tb_policy (policy_id, name) VALUES (1, '默认策略');

INSERT INTO tb_vending_machine
    (inner_code, channel_max_capacity, node_id, addr, business_type, region_id, partner_id, vm_type_id, vm_status, running_status)
VALUES
    ('VM001', 60, 1, '三里屯太古里B1', 2, 1, 1, 1, 1, '运行中'),
    ('VM002', 60, 1, '三里屯SOHO一层', 2, 1, 1, 1, 1, '运行中'),
    ('VM003', 40, 2, '五道口华联', 3, 2, 2, 2, 0, '未投放');

-- =====================================================
-- 4.8 数据完整性：tb_node 外键由 CASCADE 改为 RESTRICT
-- 删除区域/合作商时，若其下存在点位，则拒绝删除
-- =====================================================
ALTER TABLE tb_node DROP FOREIGN KEY tb_node_ibfk_1;
ALTER TABLE tb_node ADD CONSTRAINT tb_node_ibfk_1 FOREIGN KEY (region_id) REFERENCES tb_region (id) ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE tb_node DROP FOREIGN KEY tb_node_ibfk_2;
ALTER TABLE tb_node ADD CONSTRAINT tb_node_ibfk_2 FOREIGN KEY (partner_id) REFERENCES tb_partner (id) ON UPDATE RESTRICT ON DELETE RESTRICT;
