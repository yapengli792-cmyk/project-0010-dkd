<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="68px">
      <el-form-item label="设备编号" prop="innerCode">
        <el-input
          v-model="queryParams.innerCode"
          placeholder="请输入设备编号"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <!-- 列表展示 -->
    <el-table v-loading="loading" :data="vmList" @selection-change="handleSelectionChange">
      <el-table-column label="序号" type="index" width="55" align="center" />
      <el-table-column label="设备编号" align="center" prop="innerCode" />
      <el-table-column label="设备型号" align="center" prop="vmTypeId">
        <template #default="scope">
          <div v-for="item in vmTypeList" :key="item.id">
            <span v-if="item.id==scope.row.vmTypeId">{{ item.name }}</span>
          </div>
        </template>
      </el-table-column>
      <el-table-column label="详细地址" align="left" prop="addr" show-overflow-tooltip="true"/>
      <el-table-column label="运营状态" align="center" prop="vmStatus">
        <template #default="scope">
          <dict-tag :options="vm_status" :value="scope.row.vmStatus"/>
        </template>
      </el-table-column>
      <el-table-column label="设备状态" align="center" prop="vmStatus">
        <template #default="scope">
          {{ scope.row.runningStatus!=null? JSON.parse(scope.row.runningStatus).status==true?'正常':'异常' :'异常'}}
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button link type="primary" @click="getVmInfo(scope.row)" v-hasPermi="['manage:vm:query']">查看详情</el-button>
          <el-button link type="primary" @click="handleEdit(scope.row)" v-hasPermi="['manage:vm:edit']">编辑</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination
      v-show="total>0"
      :total="total"
      v-model:page="queryParams.pageNum"
      v-model:limit="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 设备详情对话框 -->
    <el-dialog :title="title" v-model="open" width="500px" append-to-body>
      <el-form ref="vmRef" :model="form" label-width="90px">
        <el-form-item label="设备编号">
          <span>{{ form.innerCode }}</span>
        </el-form-item>
        <el-form-item label="设备型号">
          <div v-for="item in vmTypeList" :key="item.id">
            <span v-if="form.vmTypeId == item.id">{{ item.name }}</span>
          </div>
        </el-form-item>
        <el-form-item label="设备容量">
          <span>{{ form.channelMaxCapacity }}</span>
        </el-form-item>
        <el-form-item label="运营状态">
          <dict-tag :options="vm_status" :value="form.vmStatus"/>
        </el-form-item>
        <el-form-item label="详细地址">
          <span>{{ form.addr }}</span>
        </el-form-item>
        <el-form-item label="合作商">
          <div v-for="item in partnerList" :key="item.id">
            <span v-if="form.partnerId == item.id">{{ item.partnerName }}</span>
          </div>
        </el-form-item>
        <el-form-item label="所属区域">
          <div v-for="item in regionList" :key="item.id">
            <span v-if="form.regionId == item.id">{{ item.regionName }}</span>
          </div>
        </el-form-item>
        <el-form-item label="上次补货时间">
          <span>{{ parseTime(form.lastSupplyTime, '{y}-{m}-{d} {h}:{i}:{s}') }}</span>
        </el-form-item>
      </el-form>
    </el-dialog>

    <!-- 编辑设备状态对话框 -->
    <el-dialog title="编辑设备状态" v-model="editOpen" width="500px" append-to-body>
      <el-form ref="editRef" :model="editForm" label-width="90px">
        <el-form-item label="设备编号">
          <span>{{ editForm.innerCode }}</span>
        </el-form-item>
        <el-form-item label="运营状态" prop="vmStatus">
          <el-radio-group v-model="editForm.vmStatus">
            <el-radio v-for="dict in vm_status" :key="dict.value" :label="parseInt(dict.value)">{{ dict.label }}</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="设备状态" prop="runningStatus">
          <el-radio-group v-model="editForm.runningStatus">
            <el-radio :label="runningNormal">正常</el-radio>
            <el-radio :label="runningAbnormal">异常</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitEdit">确 定</el-button>
          <el-button @click="cancelEdit">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Vm">
import { listVm, getVm, delVm, addVm, updateVm } from "@/api/manage/vm";
import { listVmtype } from "@/api/manage/vmtype";
import { listPartner } from "@/api/manage/partner";
import { loadAllParams } from "@/api/page";
import { listNode } from "@/api/manage/node";
import { listRegion } from "@/api/manage/region";

const { proxy } = getCurrentInstance();
const { vm_status } = proxy.useDict('vm_status');

const vmList = ref([]);
const open = ref(false);
const loading = ref(true);
const showSearch = ref(true);
const ids = ref([]);
const single = ref(true);
const multiple = ref(true);
const total = ref(0);
const title = ref("");

/* 编辑设备状态 */
const editOpen = ref(false);
const editForm = ref({});
/* 运行状态 JSON 常量（radio 选项值） */
const runningNormal = JSON.stringify({ status: true });
const runningAbnormal = JSON.stringify({ status: false });

/* 查询设备类型列表 */
const vmTypeList = ref([]);
function getVmTypeList() {
  listVmtype(loadAllParams).then((response) => {
    vmTypeList.value = response.rows;
  });
}
/* 查询合作商列表 */
const partnerList = ref([]);
function getPartnerList() {
  listPartner(loadAllParams).then((response) => {
    partnerList.value = response.rows;
  });
}
/* 查询点位列表 */
const nodeList = ref([]);
function getNodeList() {
  listNode(loadAllParams).then((response) => {
    nodeList.value = response.rows;
  });
}
/* 查询区域列表 */
const regionList = ref([]);
function getRegionList() {
  listRegion(loadAllParams).then((response) => {
    regionList.value = response.rows;
  });
}

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    innerCode: null,
    nodeId: null,
    businessType: null,
    regionId: null,
    partnerId: null,
    vmTypeId: null,
    vmStatus: null,
    runningStatus: null,
    policyId: null,
  },
  rules: {
    nodeId: [
      { required: true, message: "点位Id不能为空", trigger: "blur" }
    ],
    vmTypeId: [
      { required: true, message: "设备型号不能为空", trigger: "blur" }
    ],
  }
});

const { queryParams, form, rules } = toRefs(data);

/** 查询设备管理列表 */
function getList() {
  loading.value = true;
  listVm(queryParams.value).then(response => {
    vmList.value = response.rows;
    total.value = response.total;
    loading.value = false;
  });
}

// 取消按钮
function cancel() {
  open.value = false;
  reset();
}

// 表单重置
function reset() {
  form.value = {
    id: null,
    innerCode: null,
    channelMaxCapacity: null,
    nodeId: null,
    addr: null,
    lastSupplyTime: null,
    businessType: null,
    regionId: null,
    partnerId: null,
    vmTypeId: null,
    vmStatus: null,
    runningStatus: null,
    longitudes: null,
    latitude: null,
    clientId: null,
    policyId: null,
    createTime: null,
    updateTime: null
  };
  proxy.resetForm("vmRef");
}

/** 搜索按钮操作 */
function handleQuery() {
  queryParams.value.pageNum = 1;
  getList();
}

/** 重置按钮操作 */
function resetQuery() {
  proxy.resetForm("queryRef");
  handleQuery();
}

// 多选框选中数据
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id);
  single.value = selection.length != 1;
  multiple.value = !selection.length;
}

/** 查看详情按钮操作 */
function getVmInfo(row) {
  reset();
  const _id = row.id || ids.value
  getVm(_id).then(response => {
    form.value = response.data;
    open.value = true;
    title.value = "设备详情";
  });
}

/** 编辑按钮操作 */
function handleEdit(row) {
  getVm(row.id).then(response => {
    const data = response.data;
    // 回填运行状态（JSON 解析出 status 布尔值）
    if (data.runningStatus != null) {
      const parsed = JSON.parse(data.runningStatus);
      data.runningStatus = parsed.status == true ? '{"status":true}' : '{"status":false}';
    } else {
      data.runningStatus = '{"status":false}';
    }
    editForm.value = data;
    editOpen.value = true;
  });
}

/** 编辑提交 */
function submitEdit() {
  updateVm(editForm.value).then(response => {
    proxy.$modal.msgSuccess("修改成功");
    editOpen.value = false;
    getList();
  });
}

/** 编辑取消 */
function cancelEdit() {
  editOpen.value = false;
}

getRegionList();
getNodeList();
getPartnerList();
getVmTypeList();
getList();
</script>
