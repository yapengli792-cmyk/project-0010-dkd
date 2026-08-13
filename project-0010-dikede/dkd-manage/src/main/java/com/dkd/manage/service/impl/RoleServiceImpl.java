package com.dkd.manage.service.impl;

import java.util.List;
import com.dkd.common.utils.DateUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.dkd.manage.mapper.RoleMapper;
import com.dkd.manage.domain.Role;
import com.dkd.manage.service.IRoleService;

/**
 * 角色表Service业务层处理
 * 
 * @author itzyx
 * @date 2026-08-12
 */
@Service
public class RoleServiceImpl implements IRoleService 
{
    @Autowired
    private RoleMapper roleMapper;

    /**
     * 查询角色表
     * 
     * @param id 角色表主键
     * @return 角色表
     */
    @Override
    public Role selectRoleById(Long id)
    {
        return roleMapper.selectRoleById(id);
    }

    /**
     * 查询角色表列表
     * 
     * @param role 角色表
     * @return 角色表
     */
    @Override
    public List<Role> selectRoleList(Role role)
    {
        return roleMapper.selectRoleList(role);
    }

    /**
     * 新增角色表
     * 
     * @param role 角色表
     * @return 结果
     */
    @Override
    public int insertRole(Role role)
    {
        role.setCreateTime(DateUtils.getNowDate());
        return roleMapper.insertRole(role);
    }

    /**
     * 修改角色表
     * 
     * @param role 角色表
     * @return 结果
     */
    @Override
    public int updateRole(Role role)
    {
        role.setUpdateTime(DateUtils.getNowDate());
        return roleMapper.updateRole(role);
    }

    /**
     * 批量删除角色表
     * 
     * @param ids 需要删除的角色表主键
     * @return 结果
     */
    @Override
    public int deleteRoleByIds(Long[] ids)
    {
        return roleMapper.deleteRoleByIds(ids);
    }

    /**
     * 删除角色表信息
     * 
     * @param id 角色表主键
     * @return 结果
     */
    @Override
    public int deleteRoleById(Long id)
    {
        return roleMapper.deleteRoleById(id);
    }
}
