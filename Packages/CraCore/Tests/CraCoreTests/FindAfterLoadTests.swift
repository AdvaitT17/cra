import CraCore
import Foundation
import Testing

struct FindAfterLoadTests {
    let tab = UUID(), other = UUID()

    /// A link loaded another page in the tab with the find bar's words in it: the bar showed no matches until the words
    /// changed. The load that ended the search searches the new page once as it ends, and never again after.
    @Test func theLoadThatEndedTheSearchSearchesOnceAsItEnds() {
        var after = FindAfterLoad()
        after.loadStopped(tab)
        let first = after.loadEnded(tab)
        // A frame of the page (an ad, a widget) ends loading again and again: no search loop.
        let again = after.loadEnded(tab)
        after.loadStopped(tab)
        let next = after.loadEnded(tab)
        #expect(first && !again && next)
    }

    @Test func aLoadThatEndedNoSearchSearchesNothing() {
        var after = FindAfterLoad()
        let none = after.loadEnded(tab)
        after.loadStopped(tab)
        let elsewhere = after.loadEnded(other)
        let here = after.loadEnded(tab)
        #expect(!none && !elsewhere && here)
    }

    /// The person searched while the page loaded (typed, ⌘G): that search stands, and the load's end adds none.
    @Test func aSearchStartedMeanwhileStands() {
        var after = FindAfterLoad()
        after.loadStopped(tab)
        after.searched()
        let ended = after.loadEnded(tab)
        #expect(!ended)
    }

    @Test func onlyTheBarOverTheLoadedTabWithWordsInItSearchesAgain() {
        func again(barShown: Bool = true, barTab: UUID? = nil, shownTab: UUID? = nil, query: String = "cobalt",
                   findsWhileTyping: Bool = true) -> Bool {
            FindAfterLoad.searchesAgain(loaded: tab, barShown: barShown, barTab: barTab ?? tab, shownTab: shownTab ?? tab,
                                        query: query, findsWhileTyping: findsWhileTyping)
        }
        #expect(again())
        #expect(!again(barShown: false))
        #expect(!again(barTab: other))
        #expect(!again(shownTab: other))
        #expect(!again(query: ""))
        #expect(!again(query: "\r"))
        // In an Ask on Page conversation the field holds a question, and typing doesn't find.
        #expect(!again(findsWhileTyping: false))
    }

    /// Only another page ends the bar's search: a main-frame navigation since it searched. A frame's load is the same page.
    @Test func onlyAnotherPageEndsTheSearch() {
        #expect(!FindAfterLoad.loadEndsSearch(navigationNow: 3, searchedOn: 3), "a frame's load")
        #expect(FindAfterLoad.loadEndsSearch(navigationNow: 4, searchedOn: 3), "a link's page")
        #expect(FindAfterLoad.loadEndsSearch(navigationNow: 0, searchedOn: nil), "nothing known: as before, it ends")
    }

    /// Another page committing under the find bar closes it, as Arc's (Chrome's FindBarController) does; Cra kept it open
    /// over every page a link opened (#2149). The page it searches loaded again (a reload) keeps it, and so does a move
    /// to a #part of that page.
    @Test(.bug("https://github.com/VictorKildahl/cra/issues/2149"))
    func anotherPageClosesTheBarAReloadKeepsIt() {
        let a = "https://example.com/a?q=1"
        #expect(FindAfterLoad.pageClosesBar(searched: a, committed: "https://example.com/b"), "a link to another page")
        #expect(FindAfterLoad.pageClosesBar(searched: a, committed: "https://example.com/a?q=2"), "another query is another page")
        #expect(!FindAfterLoad.pageClosesBar(searched: a, committed: a), "a reload")
        #expect(!FindAfterLoad.pageClosesBar(searched: a, committed: a + "#part"), "a part of the same page")
        #expect(!FindAfterLoad.pageClosesBar(searched: a + "#top", committed: a), "back to the page from one of its parts")
        #expect(!FindAfterLoad.pageClosesBar(searched: nil, committed: a), "no page known: the bar stays as before")
    }
}
