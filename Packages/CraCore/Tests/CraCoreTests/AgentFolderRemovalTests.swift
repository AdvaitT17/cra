import CraCore
import Testing

/// An agent can delete the folders it made once their tabs are gone, without ever closing a tab (daagcentral, #2133).
struct AgentFolderRemovalTests {
    @Test(.bug("https://github.com/VictorKildahl/cra/issues/2133"))
    func anEmptyFolderGoes() {
        #expect(AgentFolderRemoval.plan(name: "Task", rows: 0, subfolders: 0, live: false, tabs: nil) == .delete)
        #expect(AgentFolderRemoval.plan(name: "Task", rows: 0, subfolders: 0, live: false, tabs: "today") == .delete)
    }

    @Test(.bug("https://github.com/VictorKildahl/cra/issues/2133"))
    func aFolderWithTabsStaysUnlessTheyMoveToToday() {
        guard case .refuse(let why) = AgentFolderRemoval.plan(name: "Task", rows: 2, subfolders: 0, live: false, tabs: nil) else {
            Issue.record("a folder holding tabs was deleted"); return
        }
        #expect(why.contains("2 tabs") && why.contains("tabs=\"today\""), "says what to do: \(why)")
        #expect(AgentFolderRemoval.plan(name: "Task", rows: 2, subfolders: 0, live: false, tabs: "today") == .moveRowsToTodayThenDelete)
        guard case .refuse = AgentFolderRemoval.plan(name: "Task", rows: 2, subfolders: 0, live: false, tabs: "close") else {
            Issue.record("tabs only moves to Today; nothing else is accepted"); return
        }
    }

    @Test(.bug("https://github.com/VictorKildahl/cra/issues/2133"))
    func nestedAndLiveFoldersStay() {
        for (sub, live) in [(1, false), (0, true)] {
            for tabs in [nil, "today"] as [String?] {
                guard case .refuse = AgentFolderRemoval.plan(name: "Task", rows: 0, subfolders: sub, live: live, tabs: tabs) else {
                    Issue.record("subfolders \(sub) live \(live) tabs \(tabs ?? "nil") was deleted"); continue
                }
            }
        }
    }
}
