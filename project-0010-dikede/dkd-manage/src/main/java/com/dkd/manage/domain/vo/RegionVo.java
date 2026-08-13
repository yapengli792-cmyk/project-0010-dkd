package com.dkd.manage.domain.vo;

import com.dkd.manage.domain.Region;

/**
 * 区域管理Vo对象
 * 
 * @author itzyx
 * @date 2026-08-12
 */
public class RegionVo extends Region
{
    private static final long serialVersionUID = 1L;

    /** 点位数 */
    private Integer nodeCount;

    public Integer getNodeCount() 
    {
        return nodeCount;
    }

    public void setNodeCount(Integer nodeCount) 
    {
        this.nodeCount = nodeCount;
    }
}
