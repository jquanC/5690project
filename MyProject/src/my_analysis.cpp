// 1. 工具类 (通常不变)
#include "Util/SVFUtil.h" 

// 2. 【变化】使用 LLVMModule.h 替代 LLVMModuleSet.h
#include "SVF-LLVM/LLVMModule.h" 

// 3. 【变化】SVFIRBuilder.h 现在也在 SVF-LLVM 目录下 (根据你的截图)
#include "SVF-LLVM/SVFIRBuilder.h"

// 4. 安德森指针分析相关头文件
#include "WPA/Andersen.h"

// 5. VFG 和 SVFG 相关头文件
#include "Graphs/SVFG.h"



using namespace SVF;
using namespace llvm;
using namespace std;

// 辅助函数：将 LLVM Value 转为字符串
std::string getValStr(const llvm::Value* val) {
    if (!val) return "null";
    std::string str;
    llvm::raw_string_ostream stream(str);
    val->print(stream);
    return stream.str();
}

// 辅助函数：打印 SVFG 图
void printVFG(SVFG* svfg) {
    // 将 VFG 图导出为 DOT 格式文件，便于可视化
    SVFUtil::outs() << "Dumping SVFG to .dot file...\n";
    // 这会在当前目录下生成一个名为 "svfg.dot" (或类似名字) 的文件
    svfg->dump("../output/graph/svfg_graph"); 
    SVFUtil::outs() << "Done! Please check 'svfg_graph.dot' in your directory.\n";
}

// 打印 ICFG 图
void printICFG(SVFIR* svfir) {
    // 1. 获取 ICFG 指针
    ICFG* icfg = svfir->getICFG();
    // 2. 导出 ICFG 图为 DOT 文件
    SVFUtil::outs() << "Dumping ICFG to .dot file...\n";
    std::string outputDir = "../output/graph";
    icfg->dump(outputDir + "/icfg");
}

// 辅助函数：解析一个位置的中间变量 SVFVar，根据scfg 解析为字符串
std::vector<std::string> getSVFVarAsStr(SVFG svfg, const SVFVar* var) {
    std::vector<std::string> valueStr;
    // 要知道这是个什么类型 的 节点
    
    for (SVFStmt* inEdge : var->getInEdges()) {
        return 
    }
}


// 辅助函数：将 LLVM Value 转为字符串
// 参数 printType = false 表示只打印 "%flag" 而不是 "i32 %flag"
std::string getValStr(llvm::Value* val) {
    if (!val) return "null";
    std::string str;
    llvm::raw_string_ostream stream(str);
    val->printAsOperand(stream, false); 
    return stream.str();
}

// 辅助函数：将路径约束条件写入文件
// 将约束条件 写入文件
void writeConstraintsToFile(const std::string& filename, const std::vector<std::string>& constraints) {
    std::ofstream outFile(filename);
    if (!outFile.is_open()) {
        SVFUtil::errs() << "Error: Could not open file " << filename << " for writing constraints.\n";
        return;
    }
    for (const auto& constraint : constraints) {
        outFile << constraint << "\n";
    }
    outFile.close();
    SVFUtil::outs() << "Constraints written to " << filename << "\n";
}

// 辅助函数：将 赋值语句 转为字符串
std::string getAssignStr(SVFG* svfg, const AssignStmt* assign) {
    SVFVar* lhs = assign->getRHSVar();
    auto llvmVal1 = LLVMModuleSet::getLLVMModuleSet()->getLLVMValue(lhs);
    SVFVar* rhs = assign->getLHSVar();
    auto llvmVal2 = LLVMModuleSet::getLLVMModuleSet()->getLLVMValue(rhs);
    std::string lhsStr, rhsStr;
    if (rhs->getInEdges().empty()) {
        lhsStr = getValStr(llvmVal1);
    }
    else {
        lhsStr = getSVFVarAsStr(svfg, rhs);
    }
    std::string lhsStr = getValStr(llvmVal1);
    std::string rhsStr = getValStr(llvmVal2);
    return lhsStr + " 等于 " + rhsStr + "\n";
}


// 辅助函数：将 ICmp 指令转换为字符串约束条件
std::string getLLVMValueStr(const ICmpInst* icmp, int condValue) {
    Value* lhs = icmp->getOperand(0);
    Value* rhs = icmp->getOperand(1);
    std::string lhsStr = getValStr(lhs);
    std::string rhsStr = getValStr(rhs);
    std::string predicateStr;
    switch (icmp->getPredicate()) {
        case ICmpInst::ICMP_EQ: predicateStr = "=="; break;
        case ICmpInst::ICMP_NE: predicateStr = "!="; break;
        case ICmpInst::ICMP_UGT: predicateStr = ">"; break;
        case ICmpInst::ICMP_UGE: predicateStr = ">="; break;
        case ICmpInst::ICMP_ULT: predicateStr = "<"; break;
        case ICmpInst::ICMP_ULE: predicateStr = "<="; break;
        case ICmpInst::ICMP_SGT: predicateStr = ">"; break;
        case ICmpInst::ICMP_SGE: predicateStr = ">="; break;
        case ICmpInst::ICMP_SLT: predicateStr = "<"; break;
        case ICmpInst::ICMP_SLE: predicateStr = "<="; break;
        default: predicateStr = "unknown"; break;
    }
    // 构造约束条件字符串
    std::string constraint = lhsStr + " " + predicateStr + " " + rhsStr;
    if (condValue == 0) {
        constraint = "!(" + constraint + ")\n";
    }
    else {
        constraint = "(" + constraint + ")\n";
    }
    return constraint;
}

// 辅助函数：深度优先找寻路径
std::vector<std::vector<NodeID>> findAllPaths(ICFG* icfg, NodeID* startNodeID, NodeID* endNodeID) {
    std::vector<std::vector<NodeID>> allPaths;
    std::vector<NodeID> currentPath;
    std::set<NodeID> visited;
    // 检查是否存在起点和终点
    if (!icfg->hasICFGNode(*startNodeID) || !icfg->hasICFGNode(*endNodeID)) {
        SVFUtil::outs() << "Start or end node not found in ICFG.\n";
        return allPaths;
    }
    ICFGNode* startNode = icfg->getICFGNode(*startNodeID);
    ICFGNode* endNode = icfg->getICFGNode(*endNodeID);
    std::function<void(ICFGNode*)> dfs = [&](ICFGNode* node) {
        NodeID currentID = node->getId();
        visited.insert(currentID);
        currentPath.push_back(currentID);
        if (node == endNode) {
            allPaths.push_back(currentPath);
        } else {
            for (auto edgeIt = node->OutEdgeBegin(); edgeIt != node->OutEdgeEnd(); ++edgeIt) {
                ICFGEdge* edge = *edgeIt;
                ICFGNode* nextNode = edge->getDstNode();
                NodeID nextID = nextNode->getId();
                if (visited.find(nextID) == visited.end()) {
                    dfs(nextNode);
                }
            }
        }
        currentPath.pop_back();
        visited.erase(currentID);
    };

    dfs(startNode);
    return allPaths;
}

// 辅助函数：利用 SVF 写出值依赖

// 辅助函数：读取一个路径集合 将他们转换为约束条件并写出
void writePathsConstraints(ICFG* icfg, const std::vector<std::vector<NodeID>>& allPaths, const std::string& filename, const std::set<NodeID>& targetFreeNodes) {
    std::vector<std::string> constraints;
    std::vector<std::string> onePathConstraints;
    int pathIndex = 0;
    bool ifFreed = false;
    for (const auto& path : allPaths) {
        ifFreed = false;
        onePathConstraints.clear();
        onePathConstraints.push_back("Path " + std::to_string(pathIndex++) + ": \n");
        // 检查 起始点 得到指针
        ICFGNode* startNode = icfg->getICFGNode(path[0]);
        const SVFVar* mallocRetVar = nullptr;
        if (dyn_cast<CallICFGNode>(icfg->getICFGNode(path[0]))) {
            CallICFGNode* callNode = dyn_cast<CallICFGNode>(startNode);
            const RetICFGNode* retNode = callNode->getRetICFGNode();
            mallocRetVar = retNode->getActualRet();
            SVFUtil::outs() << "Malloc returned variable: " << mallocRetVar->toString() << "\n";
        }
        for (size_t i = 0; i < path.size(); ++i) {
            NodeID currentID = path[i];
            ICFGNode* node = icfg->getICFGNode(currentID);
            for (const SVFStmt* stmt : node->getSVFStmts()) {
                // 判断是否是 free语句
                if (targetFreeNodes.find(currentID) != targetFreeNodes.end()) {
                    ICFGNode* freeNode = icfg->getICFGNode(currentID);
                    // 获取该节点的实际参数列表
                    if (dyn_cast<CallICFGNode>(freeNode)) {
                        CallICFGNode* callNode = dyn_cast<CallICFGNode>(freeNode);
                        const SVFVar* freedVar = callNode->getArgument(0); // 假设第一个参数是要释放的指针
                        //outs() << "Freed variable: " << freedVar->toString() << "\n";
                        // 检查该变量是否与 malloc 分配的变量相同
                        if (mallocRetVar == freedVar) {
                            //outs() << "[!] Found a path where malloc'd variable is freed at Node " << currentID << "Stopping this path.\n";
                            ifFreed = true;
                            
                        } 
                    }
                }
                // 判断是否是分支语句
                if (const BranchStmt* branch = dyn_cast<BranchStmt>(stmt)) {
                    std::vector<std::pair<const ICFGNode*, s32_t>> succs = branch->getSuccessors();
                    for (const auto& succPair : succs) {
                        const ICFGNode* succNode = succPair.first;
                        s32_t condValue = succPair.second;
                        if (i + 1 < path.size() && succNode->getId() == path[i + 1]) {
                            const SVFVar* conditionVar = branch->getCondition();
                            auto llvmVal = LLVMModuleSet::getLLVMModuleSet()->getLLVMValue(conditionVar);
                            if (const ICmpInst* icmp = dyn_cast<ICmpInst>(llvmVal)) {
                                std::string constraintStr = getLLVMValueStr(icmp, condValue);
                                onePathConstraints.push_back("    " + constraintStr);
                            }
                        }
                    }
                }
                // 判断是否是赋值语句
                if (const AssignStmt* assign = dyn_cast<AssignStmt>(stmt)) {
                    std::string assignStr = getAssignStr(assign);
                    onePathConstraints.push_back("    " + assignStr);
                }
            }
        }
        if (!ifFreed) {
            constraints.insert(constraints.end(), onePathConstraints.begin(), onePathConstraints.end());
        }
    }
    
    writeConstraintsToFile(filename, constraints);
}


// 找到泄漏路径 输出路径集合 
void findPathsLeak(ICFG* icfg, const std::set<NodeID>& targetMallocNodes, const std::set<NodeID>& targetFreeNodes) {
    SVFUtil::outs() << "开始检索路径\n";
    
    // 遍历每个 malloc 节点作为起点
    for (NodeID id : targetMallocNodes) {
        // 首先我们需要从起始点开始找到去malloc节点的所有路径
        std::vector<std::vector<NodeID>> allPaths2Malloc;
        // 找到函数起点ID
        // 2. 使用 ICFG 的接口获取该函数的 Entry Node
        ICFGNode* entryNode = icfg->getFunEntryICFGNode(icfg->getICFGNode(id)->getFun());
    
        // 3. 获取 ID
        NodeID entryID = entryNode->getId();
        // 4. 使用 DFS 查找所有从起始点到 malloc的路径
        std::vector<std::vector<NodeID>> pathsToMalloc = findAllPaths(icfg, &entryID, &id);
        SVFUtil::outs() << "Found " << pathsToMalloc.size() << " paths from Entry Node " << entryID << " to Malloc Node " << id << "\n";
        // 接下来找从 malloc 节点到函数退出点的所有路径
        ICFGNode* exitNode = icfg->getFunExitICFGNode(icfg->getICFGNode(id)->getFun());
        NodeID exitID = exitNode->getId();
        std::vector<std::vector<NodeID>> pathsToExit = findAllPaths(icfg, &id, &exitID);
        SVFUtil::outs() << "Found " << pathsToExit.size() << " paths from Malloc Node " << id << " to Exit Node " << icfg->getFunExitICFGNode(icfg->getICFGNode(id)->getFun())->getId() << "\n";
        
        // 现在我们将两部分路径连接起来，形成从函数入口到退出的完整路径
        std::vector<std::vector<NodeID>> allPaths;
        for (const auto& pathToMalloc : pathsToMalloc) {
            for (const auto& pathToExit : pathsToExit) {
                std::vector<NodeID> fullPath = pathToMalloc;
                // 避免重复添加 malloc 节点
                fullPath.insert(fullPath.end(), pathToExit.begin() + 1, pathToExit.end());
                allPaths.push_back(fullPath);
            }
        }
        
        // 5. 输出所有路径
        SVFUtil::outs() << "Found " << allPaths.size() << " paths from Node " << id << " to Exit Node " << exitNode->getId() << ":\n";
        int pathNum = 0;
        for (const auto& path : allPaths) {
            outs() << "Path: " << pathNum++ << " : ";
            for (size_t i = 0; i < path.size(); ++i) {
                outs() << path[i];
                if (i != path.size() - 1) outs() << " -> ";
            }
            outs() << "\n";
        }
               
        // 6. 得到对应路径约束条件 
        SVFUtil::outs() << "Path constraints for paths from Node " << id << " to Exit Node " << exitNode->getId() << ":\n";
        // 遍历所有路径
        writePathsConstraints(icfg, allPaths, "../output/constraints.txt", targetFreeNodes);
    }
    return;
}


int main(int argc, char** argv) {
    // 1. 检查命令行参数
    if (argc < 2) {
        SVFUtil::outs() << "Usage: " << argv[0] << " <input.ll>\n";
        return 1;
    }

    // 2. 准备输入文件列表
    // SVF 支持同时分析多个文件，所以这里用 vector
    std::vector<std::string> moduleNameVec;
    moduleNameVec.push_back(argv[1]);

    SVFUtil::outs() << "Step 1: Loading LLVM IR...\n";

    // 3. 加载 LLVM IR 并构建 SVFModule
    // LLVMModuleSet 是一个单例模式，负责管理所有的 LLVM 模块
    LLVMModuleSet* svfModule = LLVMModuleSet::getLLVMModuleSet();
    LLVMModuleSet::buildSVFModule(moduleNameVec);
    
    if (!svfModule) {
        SVFUtil::errs() << "Error: Failed to load the module.\n";
        return 1;
    }

    SVFUtil::outs() << "Step 2: Building SVFIR (SVF Intermediate Representation)...\n";

    // 4. 构建 SVFIR (核心中间数据结构)
    // 这是从 LLVM IR 到 SVF 稀疏值流图的转换过程
    SVFIRBuilder irBuilder;
    SVFIR* svfir = irBuilder.build();

    // 5. 验证并打印一些信息
    if (svfir) {
        SVFUtil::outs() << "SVFIR built successfully!\n";
        SVFUtil::outs() << "Total Nodes: " << svfir->getTotalNodeNum() << "\n";
        // 开始安德森指针分析
        SVFUtil::outs() << "Step 3: Running Andersen Pointer Analysis...\n";
        Andersen* ander = new Andersen(svfir);
        ander->analyze(); // 这一步会计算指针指向关系
        SVFUtil::outs() << "Step 4: Building SVFG (Value Flow Graph)...\n";
        // 构建值流图 (SVFG)
        SVFGBuilder svfgBuilder;
        // 使用指针分析的结果来构建 VFG
        SVFG* svfg = svfgBuilder.buildFullSVFG(ander);
        
        // print VFG 图
        //printVFG(svfg);
        // print ICFG 图
        printICFG(svfir);
        ICFG* icfg = svfir->getICFG();

        // 遍历 ICFG 节点，查找 malloc 调用点 和 free 调用点
        SVFUtil::outs() << "Step 5: Searching for malloc call sites and free call sites in ICFG...\n";
        int mallocCount = 0;
        int freeCount = 0;
        std::set<NodeID> targetMallocNodes;
        std::set<NodeID> targetFreeNodes;
        for (ICFG::iterator it = icfg->begin(); it != icfg->end(); ++it) {
            ICFGNode* node = it->second;
            // 检查是否是 CallBlockNode
            if (CallICFGNode* callNode = dyn_cast<CallICFGNode>(node)) {
                const FunObjVar* calledFun = callNode->getCalledFunction();
                if (calledFun) {
                    // 检查函数名是否为 malloc
                    if (calledFun->getName() == "malloc") {
                        mallocCount++;
                        targetMallocNodes.insert(callNode->getId());
                        // outs() << "--------------------------------------------\n";
                        // outs() << "Found Malloc #" << mallocCount << " (NodeID: " << node->getId() << ")\n";
                        // outs() << "--------------------------------------------\n";
                    }
                    // 检查函数名是否为 free
                    else if (calledFun->getName() == "free") {
                        freeCount++;
                        targetFreeNodes.insert(callNode->getId());
                        // outs() << "--------------------------------------------\n";
                        // outs() << "Found Free #" << freeCount << " (NodeID: " << node->getId() << ")\n";
                        // outs() << "--------------------------------------------\n";
                    }
                }
            }
        }

        SVFUtil::outs() << "Total malloc call sites found: " << mallocCount << "\n";
        // 查找路径
        SVFUtil::outs() << "Step 6: Finding paths from malloc call sites to function exits...\n";
        findPathsLeak(icfg, targetMallocNodes, targetFreeNodes);
    }

    // 6. 清理内存
    LLVMModuleSet::releaseLLVMModuleSet();

    return 0;
}





