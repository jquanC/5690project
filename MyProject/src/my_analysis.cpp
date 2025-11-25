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


// 辅助函数：将 LLVM Value 转为字符串
// 参数 printType = false 表示只打印 "%flag" 而不是 "i32 %flag"
std::string getValStr(const llvm::Value* val) {
    if (!val) return "null";
    std::string str;
    llvm::raw_string_ostream stream(str);
    val->printAsOperand(stream, false); 
    return stream.str();
}


// 辅助函数：解析一个位置的中间变量 SVFVar，根据scfg 解析为字符串
std::string getSVFVarAsStr(SVFG* svfg, const SVFVar* var) {
    std::string valueStr;
    SVFUtil::outs() << "Analyzing incoming edge for variable: " << var->toString() << "\n";
    // 如果变量为空，直接返回 "null"
    if (!var) {
        SVFUtil::outs() << "Variable is null.\n";
        return "null";
    }
    // 如果是常量，直接返回常量值
    if (var->isConstDataOrAggDataButNotNullPtr()) {
        if (const SVF::ConstFPValVar* constFP = dyn_cast<SVF::ConstFPValVar>(var)) {
            SVFUtil::outs() << "Variable is a constant FP: " << constFP->getFPValue() << "\n";
            return std::to_string(constFP->getFPValue());
        } else if (const ConstIntValVar* constInt = dyn_cast<ConstIntValVar>(var)) {
            SVFUtil::outs() << "Variable is a constant Int: " << constInt->getSExtValue() << "\n";
            SVFUtil::outs() << "返回 " << constInt->getSExtValue() << "\n";
            return std::to_string(constInt->getSExtValue());
        }
        
    }
    
    // 遍历它的入边
    for (auto it = var->InEdgeBegin(); it != var->InEdgeEnd(); ++it) {
       
        SVFStmt* edge = *it; // 获取边
        // 检测边的类型
        // 如果是 AddrStmt p = &q; 顶级变量 
        if (AddrStmt* addrStmt = dyn_cast<AddrStmt>(edge)) {
            SVFVar* baseVar = addrStmt->getRHSVar();
            valueStr.append("( %" + baseVar->getName() + " )");
            SVFUtil::outs() << "Found top-level variable: " << valueStr << "\n";
            return valueStr;
        }
        // 如果是 AssignStmt p = q; 赋值语句
        else if (AssignStmt* assign = dyn_cast<AssignStmt>(edge)){
            SVFVar* rhsVar = assign->getRHSVar();
            SVFVar* lhsVar = assign->getLHSVar();
            valueStr.append( "( " + rhsVar->getName() + " = " + getSVFVarAsStr(svfg, rhsVar) + " )");
            SVFUtil::outs() << "Found assignment statement: " << assign->toString() << "\n";
            return valueStr;
        }
        // 如果是BinaryOPStmt a = b + c;
        else if (BinaryOPStmt* multiOpnd = dyn_cast<BinaryOPStmt>(edge)){
            std::string opStr;
            switch (multiOpnd->getOpcode()) {
                case BinaryOPStmt::Add: opStr = "+"; break;
                case BinaryOPStmt::FAdd: opStr = "+"; break;
                case BinaryOPStmt::Sub: opStr = "-"; break;
                case BinaryOPStmt::FSub: opStr = "-"; break;
                case BinaryOPStmt::Mul: opStr = "*"; break;
                case BinaryOPStmt::FMul: opStr = "*"; break;
                case BinaryOPStmt::UDiv: opStr = "/"; break;
                case BinaryOPStmt::FDiv: opStr = "/"; break;
                case BinaryOPStmt::SDiv: opStr = "/"; break;
                case BinaryOPStmt::FRem: opStr = "%"; break;
                case BinaryOPStmt::URem: opStr = "%"; break;
                case BinaryOPStmt::SRem: opStr = "%"; break;
                case BinaryOPStmt::And: opStr = "&"; break;
                case BinaryOPStmt::Or: opStr = "|"; break;
                case BinaryOPStmt::Xor: opStr = "^"; break;
                case BinaryOPStmt::Shl: opStr = "<<"; break;
                case BinaryOPStmt::LShr: opStr = ">>"; break;
                case BinaryOPStmt::AShr: opStr = ">>"; break;
                default: opStr = "unknown_op"; break;
            }
            valueStr.append("( " + getSVFVarAsStr(svfg, multiOpnd->getOpVar(0)) + " " + opStr + " " +
                            getSVFVarAsStr(svfg, multiOpnd->getOpVar(1)) + " )");
            SVFUtil::outs() << "Found binary operation statement: " << multiOpnd->toString() << "\n";
            return valueStr;
        }
        // 如果是 UnaryOPStmt a = ~b;
        else if (UnaryOPStmt* unaryOp = dyn_cast<UnaryOPStmt>(edge)){
            // 假设只有取反操作
            valueStr.append("( ~" + getSVFVarAsStr(svfg, unaryOp->getOpVar()) + " )");
            SVFUtil::outs() << "Found unary operation statement: " << unaryOp->toString() << "\n";
            return valueStr;
        }
        // 其它类型语句
        else {
            SVFUtil::outs() << "Found other type of variable: " << valueStr << "\n";
            return valueStr;
        }
    }
        
    return valueStr;              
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


// 辅助函数：将 ICmp 指令转换为字符串约束条件
std::string getLLVMValueStr(SVFG* svfg, const CmpStmt* icmp, int condValue) {
    // 选择谓词
    u32_t predicate = icmp->getPredicate();
    SVFUtil::outs() << "Processing ICmp : " << icmp->toString()<< "\n";
    // 都只有两个操作数
    const SVFVar* lhs = icmp->getOpVar(0);
    const SVFVar* rhs = icmp->getOpVar(1);
    SVFUtil::outs() << "左操作数：" << lhs->toString() << "\n右操作数: "<< rhs->toString()<< "\n" ;
    std::string predicateStr;
    switch (predicate) {
        // --- 整数比较 (Integer) ---
        case CmpInst::ICMP_EQ:  predicateStr = "=="; break;
        case CmpInst::ICMP_NE:  predicateStr = "!="; break;
        
        // 有符号 (Signed) - C语言中最常见的
        case CmpInst::ICMP_SGT: predicateStr = ">"; break;
        case CmpInst::ICMP_SGE: predicateStr = ">="; break;
        case CmpInst::ICMP_SLT: predicateStr = "<"; break;
        case CmpInst::ICMP_SLE: predicateStr = "<="; break;

        // 无符号 (Unsigned) - 对应 unsigned int
        // 为了方便 Z3 Python 脚本解析，我们暂时也映射为普通符号
        // 如果你需要精确区分，可以返回 ">_u" 并在 Python 里特殊处理
        case CmpInst::ICMP_UGT: predicateStr = ">"; break;
        case CmpInst::ICMP_UGE: predicateStr = ">="; break;
        case CmpInst::ICMP_ULT: predicateStr = "<"; break;
        case CmpInst::ICMP_ULE: predicateStr = "<="; break;

        // --- 浮点比较 (Float) ---
        case CmpInst::FCMP_OEQ: predicateStr = "=="; break;
        case CmpInst::FCMP_OGT: predicateStr = ">"; break;
        case CmpInst::FCMP_OGE: predicateStr = ">="; break;
        case CmpInst::FCMP_OLT: predicateStr = "<"; break;
        case CmpInst::FCMP_OLE: predicateStr = "<="; break;
        case CmpInst::FCMP_ONE: predicateStr = "!="; break;
        
        // 处理 Unordered (包含 NaN 的情况)，暂时映射为普通符号以防崩溃
        case CmpInst::FCMP_UEQ: predicateStr = "=="; break;
        case CmpInst::FCMP_UGT: predicateStr = ">"; break;
        case CmpInst::FCMP_UGE: predicateStr = ">="; break;
        case CmpInst::FCMP_ULT: predicateStr = "<"; break;
        case CmpInst::FCMP_ULE: predicateStr = "<="; break;
        case CmpInst::FCMP_UNE: predicateStr = "!="; break;

        case CmpInst::FCMP_FALSE: predicateStr = "False"; break;
        case CmpInst::FCMP_TRUE:  predicateStr = "True"; break;

        default: predicateStr = "unknown_op"; break;
    }
    SVFUtil::outs() << "操作符号: " << predicateStr << "\n";
    // 构造约束条件字符串
    // 输出 左右两端操作符的字符串表示
    std::string lhsStr = getSVFVarAsStr(svfg, lhs);
    std::string rhsStr = getSVFVarAsStr(svfg, rhs);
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
void writePathsConstraints(ICFG* icfg, SVFG* svfg, const std::vector<std::vector<NodeID>>& allPaths, const std::string& filename, const std::set<NodeID>& targetFreeNodes) {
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
                            // 这里的conditionVar 是一个结果 我们需要知道 计算它的语句
                            CmpStmt* cmpStmt = nullptr;
                            for (auto it = conditionVar->InEdgeBegin(); it != conditionVar->InEdgeEnd(); ++it) {
                                SVFStmt* edge = *it;
                                if (const CmpStmt* cmp = dyn_cast<CmpStmt>(edge)) {
                                    cmpStmt = const_cast<CmpStmt*>(cmp);
                                    break;;
                                }
                            }
                            if (cmpStmt) {
                                std::string constraintStr = getLLVMValueStr(svfg, cmpStmt, condValue);
                                onePathConstraints.push_back(constraintStr);
                                SVFUtil::outs() << "Added constraint: " << constraintStr << "\n";
                            }else {
                                SVFUtil::outs() << "No CmpStmt found for condition variable: " << conditionVar->toString() << "\n";
                            }
                            
                            
                        }
                    }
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
void findPathsLeak(ICFG* icfg, SVFG* svfg, const std::set<NodeID>& targetMallocNodes, const std::set<NodeID>& targetFreeNodes) {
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
        writePathsConstraints(icfg, svfg, allPaths, "../output/constraints.txt", targetFreeNodes);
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
        printVFG(svfg);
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
        findPathsLeak(icfg, svfg, targetMallocNodes, targetFreeNodes);
    }

    // 6. 清理内存
    LLVMModuleSet::releaseLLVMModuleSet();

    return 0;
}





