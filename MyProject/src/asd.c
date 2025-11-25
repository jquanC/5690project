// 5. 输出所有路径
        outs() << "Found " << allPaths.size() << " paths from Node " << id << " to Exit Node " << exitNode->getId() << ":\n";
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
        outs() << "Path constraints for paths from Node " << id << " to Exit Node " << exitNode->getId() << ":\n";
        // 遍历所有路径
        int pathIndex = 0;
        // 存储该路径的约束条件
        std::vector<std::string> constraints;
        for (const auto& path : allPaths) {
            constraints.push_back("Path " + std::to_string(pathIndex++) + ": \n");
            // 遍历整个路径的节点
            for (size_t i = 0; i < path.size(); ++i) {
                ICFGNode* node = icfg->getICFGNode(path[i]);
                // 遍历该节点的所有 SVF 语句
                for (const SVFStmt* stmt : node->getSVFStmts()) {
                    // 判断是否是赋值语句
                    // if (const AssignStmt* assign = dyn_cast<AssignStmt>(stmt)) {
                    //     outs() << "    [Assign Statement] " << assign->toString() << "\n";
                    //     // 格式化输出赋值语句
                    //     outs() << "  赋值语句  " << getAssignStr(assign);
                    //     continue;
                    // }
                    // 判断是否为分支语句
                    if (const BranchStmt* branch = dyn_cast<BranchStmt>(stmt)) {
                        //outs() << "    [Branch Statement] \n ";
                        std::vector<std::pair<const ICFGNode*, s32_t>> succs = branch->getSuccessors();
                        for (const auto& succPair : succs) {
                            const ICFGNode* succNode = succPair.first;
                            s32_t condValue = succPair.second;
                            if (succNode->getId() == path[i + 1]) {
                                const SVFVar* conditionVar = branch->getCondition();
                                // outs() << "    Taking branch to Node " << succNode->getId() 
                                //        << " when condition == " << condValue << "\n"
                                //        << "    Condition : " << conditionVar->toString() << "\n";
                                // 添加约束条件输出
                                auto llvmVal = LLVMModuleSet::getLLVMModuleSet()->getLLVMValue(conditionVar);
                                // 格式化约束条件
                                if (const ICmpInst* icmp = dyn_cast<ICmpInst>(llvmVal)) {
                                    constraints.push_back(getLLVMValueStr(icmp, condValue));
                                }
                            }   
                        }
                    }
                }
            }
            //outs() << "---- End of path ----\n";
        }
        // 将该路径的约束条件写入文件
        // 如果constraints 只有开头的标记，则添加一个默认条件
        if (constraints.size() == 1) {
            constraints.push_back("true\n");
        }
        std::string filename = "../output/constraints.txt";
        writeConstraintsToFile(filename, constraints);  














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

// 辅助函数：读取一个路径集合 将他们转换为约束条件并写出
void getConstraintFromPaths(ICFG* icfg, const std::vector<std::vector<NodeID>>& paths, const std::string& outputFilename) {
    std::vector<std::string> allConstraints;
    for (const auto& path : paths) {
        std::vector<std::string> pathConstraints;
        for (size_t i = 0; i < path.size() - 1; ++i) {
            NodeID currentID = path[i];
            NodeID nextID = path[i + 1];
            ICFGNode* currentNode = icfg->getICFGNode(currentID);
            // 遍历当前节点的出边，找到通向下一个节点的边
            for (auto edgeIt = currentNode->OutEdgeBegin(); edgeIt != currentNode->OutEdgeEnd(); ++edgeIt) {
                ICFGEdge* edge = *edgeIt;
                if (edge->getDstNode()->getId() == nextID) {
                    // 找到对应边，检查是否为条件分支边
                    if (edge->getEdgeKind() == ICFGEdge::ConditionalBranch) {
                        // 获取条件值
                        s64_t condValue = edge->getConditionValue();
                        // 获取对应的 ICmp 指令
                        const SVFStmtList& stmts = currentNode->getSVFStmts();
                        for (const SVFStmt* stmt : stmts) {
                            if (const ICmpStmt* icmpStmt = dyn_cast<ICmpStmt>(stmt)) {
                                const ICmpInst* icmpInst = icmpStmt->getICmpInst();
                                std::string constraintStr = getLLVMValueStr(icmpInst, condValue);
                                pathConstraints.push_back(constraintStr);
                            }
                        }
                    }
                }
            }
        }
        // 将该路径的约束条件合并为一个字符串
        std::string combinedConstraints;
        for (const auto& constr : pathConstraints) {
            combinedConstraints += constr;
        }
        allConstraints.push_back(combinedConstraints);
    }
    // 将所有路径的约束条件写入文件
    writeConstraintsToFile(outputFilename, allConstraints);
}


// 1. 检查起点
        if (!icfg->hasICFGNode(id)) continue;
        ICFGNode* startNode = icfg->getICFGNode(id);
        // 得到这个 malloc 的返回值变量
        SVFUtil::outs() << "Analyzing paths from Malloc Node " << id << "...\n";
        const SVFVar* mallocRetVar = nullptr;
        if (dyn_cast<CallICFGNode>(startNode)) {
            CallICFGNode* callNode = dyn_cast<CallICFGNode>(startNode);
            const RetICFGNode* retNode = callNode->getRetICFGNode();
            mallocRetVar = retNode->getActualRet();
            SVFUtil::outs() << "Malloc returned variable: " << mallocRetVar->toString() << "\n";
        }
        // 2. 获取终点 (Exit)
        const FunObjVar* fun = startNode->getFun();
        ICFGNode* exitNode = icfg->getFunExitICFGNode(fun);
        // 3. 检查终点是否存在
        if (!exitNode) {
            outs() << "[-] No exit node for Node " << id << "\n";
            continue;
        }
        // 4. 使用 DFS 查找所有路径
        std::vector<std::vector<NodeID>> allPaths;
        std::vector<NodeID> currentPath;
        std::set<NodeID> visited;
        bool shouldStopPath = false;

        std::function<void(ICFGNode*)> dfs = [&](ICFGNode* node) {
            NodeID currentID = node->getId();
            visited.insert(currentID);
            currentPath.push_back(currentID);
            if (targetFreeNodes.find(currentID) != targetFreeNodes.end()) {
                // 遇到 free 节点，查看释放指针是否为 malloc 分配的指针
                //outs() << "Encountered free node at Node " << currentID << "\n";
                // 得到 释放节点 
                ICFGNode* freeNode = icfg->getICFGNode(currentID);
                // 获取该节点的实际参数列表
                if (dyn_cast<CallICFGNode>(freeNode)) {
                    CallICFGNode* callNode = dyn_cast<CallICFGNode>(freeNode);
                    const SVFVar* freedVar = callNode->getArgument(0); // 假设第一个参数是要释放的指针
                    //outs() << "Freed variable: " << freedVar->toString() << "\n";
                    // 检查该变量是否与 malloc 分配的变量相同
                    if (mallocRetVar == freedVar) {
                        //outs() << "[!] Found a path where malloc'd variable is freed at Node " << currentID << "Stopping this path.\n";
                        shouldStopPath = true;
                    } else {
                        //outs() << "[*] Freed variable does not match malloc'd variable. Continuing search.\n";
                    }
                }
            }
            if (node == exitNode) {
                allPaths.push_back(currentPath);
            }else {
                for (auto edgeIt = node->OutEdgeBegin(); edgeIt != node->OutEdgeEnd(); ++edgeIt) {
                    ICFGEdge* edge = *edgeIt;
                    ICFGNode* nextNode = edge->getDstNode();
                    NodeID nextID = nextNode->getId();
                    if (visited.find(nextID) == visited.end()) {
                        if (shouldStopPath) {
                            //outs() << "Path stopped before Node " << nextID << "\n";
                            shouldStopPath = false;
                            continue;
                        }
                        dfs(nextNode);
                    }
                }
            }
            currentPath.pop_back();
            visited.erase(currentID);
        };
        dfs(startNode);