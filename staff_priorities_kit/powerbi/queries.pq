// Create two TEXT parameters first: pServer (e.g. localhost) and pDatabase (EagleNest).
// One blank query per block, named as in the comment. Storage mode: Import.

// ---- Query: FactStaffPriority
let
    Source = Sql.Database(pServer, pDatabase),
    Data = Source{[Schema="rpt", Item="vw_StaffPriority"]}[Data],
    Typed = Table.TransformColumnTypes(Data, {
        {"PriorityID", type text}, {"PriorityName", type text},
        {"OwnerKey", Int64.Type}, {"CoordinatorKey", Int64.Type},
        {"PriorityLevel", type text}, {"SequenceNo", Int64.Type},
        {"StatusName", type text}, {"RAG", type text},
        {"BestPossibleDate", type date}, {"BestPossibleTime", type time},
        {"ExpectedDate", type date}, {"ExpectedTime", type time},
        {"DeadlineDate", type date}, {"DeadlineTime", type time},
        {"NextUpdateUtc", type datetime}, {"BestPossibleDueUtc", type datetime},
        {"ExpectedDueUtc", type datetime}, {"DeadlineDueUtc", type datetime}})
in
    Typed

// ---- Query: DimOwner
let
    Source = Sql.Database(pServer, pDatabase),
    Data = Source{[Schema="rpt", Item="vw_Owner"]}[Data]
in
    Data

// ---- Query: DimCoordinator
let
    Source = Sql.Database(pServer, pDatabase),
    Data = Source{[Schema="rpt", Item="vw_Coordinator"]}[Data]
in
    Data

// ---- Query: DimStatus
let
    Source = Sql.Database(pServer, pDatabase),
    Data = Source{[Schema="rpt", Item="vw_Status"]}[Data]
in
    Data
