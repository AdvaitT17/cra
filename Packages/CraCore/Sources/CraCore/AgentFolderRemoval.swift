/// What an agent's `folder_delete` does with a folder (#2133). It never closes or archives a tab: an empty folder goes; one
/// that still holds tabs goes only when the agent asks for them to move to Today first (`tabs: "today"`). A folder with
/// folders inside stays, and so does a live folder, which is the user's subscription to a service.
public enum AgentFolderRemoval: Equatable, Sendable {
    case delete
    case moveRowsToTodayThenDelete
    case refuse(String)

    /// `rows` counts the tabs and splits directly in the folder; `subfolders` the folders in it.
    public static func plan(name: String, rows: Int, subfolders: Int, live: Bool, tabs: String?) -> AgentFolderRemoval {
        if live { return .refuse("\(name) is a live folder; the user removes it in Cra.") }
        if subfolders > 0 { return .refuse("\(name) has folders inside it; delete or move those first.") }
        if let tabs, tabs != "today" { return .refuse("tabs can only be \"today\"; folder_delete never closes tabs.") }
        if rows == 0 { return .delete }
        if tabs == "today" { return .moveRowsToTodayThenDelete }
        return .refuse("\(name) still holds \(rows) tab\(rows == 1 ? "" : "s"). Move or close them first, or pass tabs=\"today\" to move them to Today.")
    }
}
