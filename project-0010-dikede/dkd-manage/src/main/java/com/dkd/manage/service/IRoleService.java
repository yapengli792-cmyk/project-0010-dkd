package com.dkd.manage.service;

import java.util.List;
import com.dkd.manage.domain.Role;

/**
 * 角色表Service接口
 * 
 * @author itzyx
 * @date 2026-08-12
 */
public interface IRoleService 
{
    /**
     * 查询角色表
     * 
     * @param id 角色表主键
     * @return 角色表
     */
    public Role selectRoleById(Long id);

    /**
     * 查询角色表列表
     * 
     * @param role 角色表
     * @return 角色表集合
     */
    public List<Role> selectRoleList(Role role);

    /**
     * 新增角色表
     * 
     * @param role 角色表
     * @return 结果
     */
    public int insertRole(Role role);

    /**
     * 修改角色表
     * 
     * @param role 角色表
     * @return 结果
     */
    public int updateRole(Role role);

    /**
     * 批量删除角色表
     * 
     * @param ids 需要删除的角色表主键集合
     * @return 结果
     */
    public int deleteRoleByIds(Long[] ids);

    /**
     * 删除角色表信息
     * 
     * @param id 角色表主键
     * @return 结果
     */
    public int deleteRoleById(Long id);
}
