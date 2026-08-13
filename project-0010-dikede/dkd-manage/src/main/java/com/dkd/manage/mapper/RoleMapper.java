package com.dkd.manage.mapper;

import java.util.List;
import com.dkd.manage.domain.Role;

/**
 * 角色表Mapper接口
 * 
 * @author itzyx
 * @date 2026-08-12
 */
public interface RoleMapper 
{
    /**
     * 查询角色表
     * 
     * @param id 角色表主键
     * @return 角色表
     */
    public Role selectRoleById(Long id);

    /**
     * 根据角色id查询角色表
     * 
     * @param id 角色表主键
     * @return 角色表
     */
    public Role selectRoleByRoleId(Long id);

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
     * 删除角色表
     * 
     * @param id 角色表主键
     * @return 结果
     */
    public int deleteRoleById(Long id);

    /**
     * 批量删除角色表
     * 
     * @param ids 需要删除的数据主键集合
     * @return 结果
     */
    public int deleteRoleByIds(Long[] ids);
}
