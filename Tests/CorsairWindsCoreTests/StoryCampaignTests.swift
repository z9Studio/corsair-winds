import Testing
@testable import CorsairWindsCore
@testable import CorsairWindsMedia

@Suite("8-Act Branching Story Campaign & Nemesis Duels")
struct StoryCampaignTests {
    @Test("All 48 chapters, 18 epilogues, and every dialogue speaker portrait artKey are valid")
    func allFortyEightChaptersAndSpeakerArtValid() {
        var honorifics: Set<String> = []
        for captain in CaptainID.allCases {
            let chapters = StoryCatalog.storyChapters(for: captain)
            #expect(chapters.count == 8, "Expected 8 chapters for \(captain.rawValue)")
            #expect(chapters.map(\.chapter) == Array(1...8))
            #expect(chapters[1].kind == .gatherIntel)
            #expect(chapters[4].kind == .huntNemesis && chapters[4].nemesisSpec != nil)
            #expect(chapters[5].kind == .liberatePort)
            #expect(chapters[7].kind == .huntNemesis && chapters[7].nemesisSpec != nil)
            #expect(chapters[7].completionScene.triggersVictoryOnClose == true)

            let sampleState = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: captain, customCaptainName: "Anne Bonny", seed: 91)
            let opening = StoryCatalog.openingScene(for: sampleState, firstTargetPortName: "Havana")
            for beat in opening.beats {
                #expect(ArtCatalog.hasArt(named: beat.artKey), "Missing portrait art \(beat.artKey) in opening \(captain)")
                #expect(!beat.dialogue.contains("{PORT}"))
            }

            for ch in chapters {
                let instantiated = StoryEngine.instantiateScene(ch.completionScene, portName: "Cartagena", state: sampleState)
                #expect(!instantiated.beats.isEmpty)
                for beat in instantiated.beats {
                    #expect(ArtCatalog.hasArt(named: beat.artKey), "Missing portrait art \(beat.artKey) in \(ch.completionScene.id)")
                    #expect(!beat.dialogue.contains("{PORT}"))
                    if captain == .custom {
                        #expect(beat.speakerName != "Free Captain")
                    }
                }
            }

            for alignment in StoryAlignment.allCases {
                let ep = StoryCatalog.epilogue(for: captain, displayName: sampleState.captainDisplayName, alignment: alignment)
                #expect(!ep.honorific.isEmpty)
                #expect(ep.chronicle.count > 140)
                honorifics.insert(ep.honorific)
            }
        }
        #expect(honorifics.count == 18)
    }

    @Test("Full 8-chapter campaign playthrough succeeds across all 6 captains and all 3 alignments")
    func fullEightChapterPlaythroughAllCaptains() throws {
        let testPlan: [(CaptainID, StoryAlignment)] = [
            (.rowan, .crown),
            (.clara, .merchant),
            (.bastian, .corsair),
            (.mateo, .crown),
            (.amara, .merchant),
            (.custom, .corsair)
        ]

        for (idx, pair) in testPlan.enumerated() {
            let (captain, desiredAlignment) = pair
            var rng = SeededRandom(seed: UInt64(500 + idx * 37))
            var state = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: captain, customCaptainName: "Captain Vane", seed: UInt64(400 + idx))

            // Opening scene present right at start of Story Mode
            #expect(state.story.pendingScene != nil)
            StoryEngine.resolvePendingScene(state: &state)
            #expect(state.story.pendingScene == nil)

            for expectedChapter in 1...8 {
                #expect(state.storyChapter == expectedChapter)
                let quest = try #require(state.activeQuests.first(where: { $0.isMainStory }))
                #expect(quest.chapterIndex == expectedChapter)

                switch quest.kind {
                case .deliverGoods:
                    let good = try #require(quest.commodity)
                    if let dest = quest.targetPortID { state.currentPortID = dest }
                    state.ship.cargo[good] = quest.requiredQuantity
                    #expect(QuestEngine.canTurnIn(quest, state: state))
                    _ = QuestEngine.turnIn(questID: quest.id, state: &state, rng: &rng)

                case .gatherIntel:
                    let dest = try #require(quest.targetPortID)
                    state.currentPortID = dest
                    #expect(QuestEngine.activeTavernIntelQuest(at: dest, state: state)?.id == quest.id)
                    let note = QuestEngine.completeTavernIntel(at: dest, state: &state, rng: &rng)
                    #expect(note != nil)

                case .huntPirates:
                    for _ in 0..<quest.requiredQuantity {
                        QuestEngine.recordPirateVictory(state: &state)
                    }
                    _ = QuestEngine.turnIn(questID: quest.id, state: &state, rng: &rng)

                case .huntNemesis:
                    let dest = try #require(quest.targetPortID)
                    if state.currentPortID == dest {
                        state.currentPortID = "port_royale"
                    }
                    state.ship = PlayerShip(name: state.ship.name, shipClass: .frigate, trait: .heavyCannon, cannons: 24, ownedItems: state.ownedItems)
                    state.ship.specialAmmo[.idolBombs] = 4
                    let outcome = VoyageEngine.startVoyage(to: dest, state: &state, rng: &rng)
                    #expect(outcome?.triggeredCombat == true)
                    #expect(state.combat?.linkedQuestID == quest.id)
                    let spec = try #require(quest.nemesisSpec)
                    #expect(state.combat?.enemies.first?.name == spec.flagshipName)

                    // Defeat the Nemesis flagship & escorts
                    while state.combat?.isResolved == false {
                        _ = CombatEngine.fireSpecialAmmo(.idolBombs, state: &state, rng: &rng)
                        if state.combat?.selectedEnemyID == nil, let eid = state.combat?.aliveEnemies.first?.id {
                            CombatEngine.selectEnemy(eid, state: &state)
                        }
                        _ = CombatEngine.tick(dt: 0.25, state: &state, rng: &rng)
                    }
                    #expect(state.combat?.playerWon == true)
                    _ = CombatEngine.finalizeResolvedCombat(state: &state, rng: &rng)

                case .liberatePort:
                    let piratePort = try #require(quest.targetPortID)
                    state.ship = PlayerShip(name: state.ship.name, shipClass: .galleon, trait: .heavyCannon, cannons: 20, ownedItems: state.ownedItems)
                    state.ship.specialAmmo[.idolBombs] = 4
                    let outcome = VoyageEngine.startVoyage(to: piratePort, state: &state, rng: &rng)
                    #expect(outcome?.triggeredCombat == true)
                    #expect(state.combat?.isFortAssault == true)
                    while state.combat?.isResolved == false {
                        _ = CombatEngine.fireSpecialAmmo(.idolBombs, state: &state, rng: &rng)
                        if state.combat?.selectedEnemyID == nil, let eid = state.combat?.aliveEnemies.first?.id {
                            CombatEngine.selectEnemy(eid, state: &state)
                        }
                        _ = CombatEngine.tick(dt: 0.25, state: &state, rng: &rng)
                    }
                    _ = CombatEngine.finalizeResolvedCombat(state: &state, rng: &rng)

                case .amassWealth:
                    state.debt = 0
                    state.gold = max(state.gold, quest.requiredQuantity)
                    QuestEngine.evaluatePassiveQuests(state: &state)
                    #expect(QuestEngine.canTurnIn(quest, state: state))
                    _ = QuestEngine.turnIn(questID: quest.id, state: &state, rng: &rng)

                case .deliverDispatch:
                    if let dest = quest.targetPortID { state.currentPortID = dest }
                    _ = QuestEngine.turnIn(questID: quest.id, state: &state, rng: &rng)
                }

                // Every chapter queues its dramatic completion scene
                let scene = try #require(state.story.pendingScene, "Missing completion scene on Ch.\(expectedChapter) for \(captain)")
                if !scene.choices.isEmpty {
                    let pick = try #require(scene.choices.first(where: { $0.effect.alignment == desiredAlignment }))
                    StoryEngine.resolvePendingScene(choiceID: pick.id, state: &state)
                } else {
                    StoryEngine.resolvePendingScene(state: &state)
                }
            }

            #expect(state.isVictory == true)
            #expect(state.currentAlignment == desiredAlignment)
            #expect(state.story.hasActiveAlignmentPerk == true)
            #expect(state.unlockedShipClasses.contains(.manOWar))
            #expect(state.unlockedCommodities.contains(.gems))
            if captain == .bastian {
                // Bastian's Corsair choices wiped his 60,000g starting blood-debt!
                #expect(state.debt == 0)
            }
        }
    }

    @Test("Alignment perks modify docking fees, bank interest, and combat bounties, and early liberation never soft-locks Ch.6")
    func alignmentPerksAndEarlyLiberationGuard() throws {
        var state = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .clara, seed: 404)
        var rng = SeededRandom(seed: 405)

        state.story.crownScore = 2
        #expect(StoryEngine.dockingFeeMultiplier(for: state) == 0.75)
        #expect(StoryEngine.questGoldMultiplier(for: state) == 1.10)

        state.story.merchantScore = 3
        #expect(StoryEngine.bankYieldMultiplier(for: state) == 1.15)
        #expect(StoryEngine.sellPriceMultiplier(for: state) == 1.03)

        state.story.corsairScore = 4
        #expect(StoryEngine.combatBountyMultiplier(for: state) == 1.15)
        #expect(StoryEngine.customsRiskMultiplier(for: state) == 0.80)

        // Liberate all pirate ports early before Chapter 6
        for pid in state.activePortIDs where state.ports[pid]?.isPirateHeld == true {
            state.ports[pid]?.isPirateHeld = false
            state.liberatedPortIDs.insert(pid)
        }
        state.activeQuests.removeAll()
        state.storyChapter = 6
        QuestEngine.spawnCurrentStoryQuest(state: &state, rng: &rng)
        let ch6 = try #require(state.activeQuests.first)
        #expect(ch6.kind == .liberatePort)
        #expect(QuestEngine.canTurnIn(ch6, state: state))

        #expect(state.activePortIDs.count == 10)
        GameEngine.expandToFullCaribbean(state: &state, rng: &rng)
        #expect(state.activePortIDs.count == 20)
    }

    @Test("Dynamic mid-voyage harbor story encounters use valid artKeys and never repeat")
    func dynamicHarborEncountersValidAndUnique() {
        var state = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .rowan, seed: 909)
        StoryEngine.resolvePendingScene(state: &state)
        state.activeQuests.removeAll()

        let templates = StoryHarborEncounters.allTemplates(for: state)
        #expect(templates.count == 4)
        for enc in templates {
            #expect(enc.choices.count == 3)
            for beat in enc.beats {
                #expect(ArtCatalog.hasArt(named: beat.artKey))
            }
        }

        let safePort = state.activePortIDs.first(where: { $0 != state.currentPortID && state.ports[$0]?.isPirateHeld == false }) ?? "havana"
        var rng = SeededRandom(seed: 1234)
        var triggered = 0
        for _ in 0..<45 {
            StoryHarborEncounters.triggerOnArrivalIfEligible(at: safePort, fromCombat: false, state: &state, rng: &rng)
            if state.story.pendingScene != nil {
                triggered += 1
                StoryEngine.resolvePendingScene(state: &state)
            }
        }
        #expect(triggered == 4)
        #expect(state.story.seenEncounterIDs.count == 4)
    }
}
