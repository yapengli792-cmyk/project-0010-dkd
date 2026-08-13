package com.dkd.manage.domain.vo;

import com.dkd.manage.domain.Partner;

/**
 * 合作商管理Vo对象
 * 
 * @author itzyx
 * @date 2026-08-12
 */
public class PartnerVo extends Partner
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
