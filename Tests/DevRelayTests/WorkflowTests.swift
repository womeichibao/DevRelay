import Foundation
import SwiftUI

@main
@MainActor
struct WorkflowTests {
    static func main() async throws {
        let tests = Self()
        try await tests.routesApprovedTaskAndResult()
        try await tests.sendsRequirementToBusinessAndArchivesIt()
        try tests.archiveRoleWorksForDeveloperAndBlocksBusiness()
        try tests.gitBranchReadsHeadAndWorktreePointer()
        try tests.projectDirectoryExistsChecksFolder()
        try await tests.requiresExplicitReviewAfterAnUncertainSend()
        try await tests.recoversUnfinishedCardWithoutSendingAgain()
        try await tests.usesTheEnabledModelCatalog()
        try tests.migratesExistingModelsAndRolePrompts()
        try await tests.mentionsCreateCardsBeforeSending()
        try await tests.usesTheProjectDirectoryAndQuickModel()
        try await tests.sendsAttachmentFromItsLocalSnapshot()
        try await tests.attachesFilesToAMentionUntilApproval()
        try tests.rendersMarkdownFromConversationHistory()
        try await tests.userMessageAppearsBeforeReply()
        try await tests.mentionsAskAIBeforeCreatingCards()
        try await tests.activityIsStoredWithReply()
        try await tests.mentionsAskAIForEveryRole()
        try tests.toolActivityFromRealCalls()
        try await tests.streamingShowsPartialTextAndCancelKeepsIt()
        try tests.localUserMessageAppearsOnceAfterHistoryMerge()
        try tests.scrollStaysPutWhenScrolledUp()
        try tests.historyMergeMatchesByNativeID()
        try await tests.nativeIDsAreStampedOnFinishedTurn()
        try await tests.cancelThenSendAgain()
        try await tests.cancelledCardWaitsForDeliveryCheck()
        try tests.adapterParsingIsDefensive()
        try tests.pendingCardCountsPerRole()
        try tests.projectUnreadCountsSumRoles()
        try tests.relativeTimeStrings()
        try await tests.retryRegeneratesLastReply()
        try tests.duplicateProposalsAreDeduped()
        try tests.decodeKeepsValidCardsAndReportsLoss()
        try tests.claudeNativeIDsMatchByContent()
        try tests.codexHistoryKeepsOnlyRecentMessages()
        try tests.awaitingCardsAreOldestFirst()
        try await tests.retryAfterFailedTurn()
        try await tests.sendWaitsUntilMessageCanBeSaved()
        try tests.dataBackupKeepsPreviousSave()
        try tests.conversationSearchFindsMatches()
        try tests.conversationSearchOptionsMatchCaseAndWholeWord()
        try tests.conversationSearchAttachmentsOnly()
        try tests.conversationSearchCancelledOnly()
        try tests.conversationSearchOptionsHasActiveOptionDetectsSwitches()
        try tests.globalSearchOptionsMatchCaseAndWholeWord()
        try tests.globalSearchHighlightAndSnippetRespectOptions()
        try tests.globalSearchPreferencesRoundTripAndFallback()
        try tests.handoffPanePreferencesRoundTripAndFallback()
        try tests.attachmentListPreferencesRoundTripAndFallback()
        try tests.branchAttachmentsFilterByTimeRange()
        try tests.branchAttachmentsHasActiveFilterDetectsNonDefaults()
        try tests.slashCommandsMatchAndExpand()
        try tests.slashMatchingIncludesPromptTemplates()
        try tests.slashTemplateHintShowsBodyPreview()
        try tests.cardFilterAppliesStatusTargetQuery()
        try tests.cardFilterKeywordMatchesAcceptanceAndNote()
        try tests.cardFilterAppliesTimeRange()
        try tests.cardFilterAppliesNotedOnly()
        try tests.cardFilterAppliesAttachmentsOnly()
        try tests.cardFilterAppliesUncheckedAcceptanceOnly()
        try tests.cardFilterAppliesKind()
        try tests.cardFilterVisibleComposesFilterAndSort()
        try tests.conversationExportMarkdown()
        try tests.conversationExportIncludesAnswerModel()
        try tests.conversationExportMarksCancelledReply()
        try tests.conversationExportIncludesQuotedText()
        try tests.conversationExportIncludesRoleNote()
        try tests.projectExportIncludesProjectNote()
        try tests.codeBlockFileSuggestedFilename()
        try tests.replyFilenameUsesFirstLine()
        try tests.promptFilenameUsesFirstLine()
        try tests.exportStarredMessagesOnly()
        try tests.mentionTargetSummaryListsRecipients()
        try tests.quickSwitchFiltersAndSorts()
        try tests.quickSwitchKeepsRunningFlag()
        try tests.quickSwitchItemCarriesRoleNote()
        try tests.quickSwitchItemCarriesUnreadCount()
        try tests.quickSwitchItemCarriesDraftFlag()
        try tests.quickSwitchItemCarriesLastMessageAt()
        try tests.quickSwitchGroupsByProject()
        try tests.roleOrderingPutsPinnedFirst()
        try tests.roleOrderingMoveKeepsGroups()
        try tests.moveRolePersistsOrder()
        try tests.pinTogglePersists()
        try tests.messageQuoteFormatsQuote()
        try tests.messageQuoteStripLabelTakesFirstLine()
        try tests.roleNoteIsSavedWithRole()
        try await tests.unreadCountMarksReadOnSelect()
        try tests.cardTimelineShowsCreatedAndStatus()
        try tests.cardCancelStampsUpdated()
        try await tests.cancelledCardCanBeRestored()
        try tests.composerDraftsSurviveRestart()
        try tests.sentPromptHistoryPersistsPerRole()
        try await tests.messageStarTogglePersists()
        try tests.starredMessageDecodesFromOldData()
        try tests.oldRelayDataDecodesWithoutNewFields()
        try tests.relayMessageQuoteIDDecodesWithDefaultNil()
        try tests.conversationExportMarksStarred()
        try tests.conversationExportIncludesTimestamps()
        try tests.conversationExportFilenameHasDate()
        try tests.turnElapsedStrings()
        try tests.keyboardShortcutsList()
        try tests.keyboardShortcutsFilterMatchesKeysAndAction()
        try tests.keyboardShortcutsTextListsKeysAndActions()
        try tests.keyboardShortcutsLineMatchesText()
        try tests.promptTemplatesSaveDeleteAndInsert()
        try tests.promptTemplateSavedFromSentMessage()
        try tests.promptTemplateDuplicateInsertsCopyAfterOriginal()
        try tests.promptTemplatesMovedReorders()
        try tests.promptTemplatesExportImportMerges()
        try tests.acceptanceChecklistParsesAndToggles()
        try tests.acceptanceChecklistProgressIsRatio()
        try tests.acceptanceChecklistUncheckedTextListsOnlyUnchecked()
        try tests.acceptanceChecklistAllTextKeepsCheckedState()
        try tests.acceptanceChecklistLineKeepsCheckedState()
        try tests.acceptanceChecklistTextCopiesWholeCard()
        try tests.acceptanceChecklistTogglePersists()
        try tests.acceptanceChecklistToggleAllSelectsAndClears()
        try tests.conversationExportPlainTextAndJSON()
        try tests.branchAttachmentsCollectInOrder()
        try tests.recentRolesRecordAndLoad()
        try tests.recentRolesRemoveSingleEntry()
        try tests.messageDaysGroupsByDayAndLabels()
        try tests.messageDaysFullLabelAlwaysWritesYear()
        try tests.messageJumpNextStarredCycles()
        try tests.messageJumpPreviousStarredCycles()
        try tests.messageJumpNextOwnSkipsHandoff()
        try tests.messageJumpPreviousOwnSkipsHandoff()
        try tests.messageJumpNextHandoffOnlyCards()
        try tests.messageJumpPreviousHandoffOnlyCards()
        try tests.messageJumpNextAttachmentSkipsEmpty()
        try tests.messageJumpPreviousAttachmentSkipsEmpty()
        try await tests.regenerateCurrentTurnShortcut()
        try await tests.copyLastReplyShortcut()
        try tests.templatesShortcutRegistered()
        try tests.panelShortcutsRegistered()
        try tests.stopAllShortcutRegistered()
        try tests.exportConversationShortcutRegistered()
        try tests.visitHistoryRecordsAndTruncates()
        try tests.visitBackForwardAcrossBranches()
        try tests.reviewNextPendingCardPicksOldest()
        try await tests.copyLastPromptShortcut()
        try await tests.starLastReplyShortcut()
        try await tests.quoteLastReplyShortcut()
        try tests.pinCurrentRoleShortcut()
        try await tests.markAllReadShortcut()
        try tests.duplicateCurrentRoleShortcut()
        try tests.archiveCurrentRoleShortcut()
        try tests.roleSettingsShortcut()
        try tests.openProjectFinderShortcut()
        try tests.moveCurrentProjectShortcut()
        try tests.projectSettingsShortcut()
        try tests.exportProjectShortcut()
        try tests.copyProjectDirectoryShortcut()
        try tests.starredOnlyShortcut()
        try tests.speakerFilterShortcut()
        try await tests.expandLongMessagesShortcut()
        try tests.collapseOldDaysShortcut()
        try await tests.copyConversationShortcut()
        try tests.addAttachmentShortcut()
        try tests.composerPreviewShortcut()
        try tests.clearDraftAttachmentsShortcut()
        try await tests.clearQueueShortcut()
        try tests.refreshSessionShortcut()
        try tests.openProjectTerminalShortcut()
        try tests.copyProjectNameShortcut()
        try tests.copyGitBranchShortcut()
        try await tests.copyProjectMarkdownShortcut()
        try tests.cycleAppearanceShortcut()
        try tests.copyRoleNameShortcut()
        try tests.copyRoleConfigShortcut()
        try tests.copyRoleSessionShortcut()
        try await tests.markCurrentUnreadShortcut()
        try await tests.jumpFirstUnreadShortcut()
        try tests.exportBackupShortcut()
        try tests.importBackupShortcut()
        try tests.toggleHandoffTabShortcut()
        try tests.copyProjectNoteShortcut()
        try tests.copyRoleNoteShortcut()
        try await tests.starLastPromptShortcut()
        try await tests.quoteLastPromptShortcut()
        try await tests.saveLastReplyShortcut()
        try await tests.editLastPromptShortcut()
        try await tests.saveLastPromptAsTemplateShortcut()
        try tests.goToBusinessShortcut()
        try tests.cycleModelPreviousShortcut()
        try tests.toggleEnterSendsShortcut()
        try await tests.copyLastReplyPlainShortcut()
        try tests.exportConversationPDFShortcut()
        try tests.copyRoleModelShortcut()
        try await tests.markCurrentReadShortcut()
        try tests.copyCurrentDraftShortcut()
        try tests.exportHandoffRecordsShortcut()
        try await tests.clearCurrentConversationShortcut()
        try tests.toggleTurnNotificationsShortcut()
        try tests.toggleFailureOnlyNotificationsShortcut()
        try tests.exportConversationHTMLShortcut()
        try tests.exportConversationPlainTextShortcut()
        try tests.deleteCurrentRoleShortcut()
        try tests.selectRoleByNumberShortcut()
        try tests.exportConversationJSONShortcut()
        try await tests.deleteCurrentProjectShortcut()
        try tests.saveCurrentDraftAsTemplateShortcut()
        try await tests.markAllProjectsReadShortcut()
        try tests.moveCurrentRoleShortcut()
        try tests.clearFinishedCardsShortcut()
        try await tests.clearCurrentTurnHistoryShortcut()
        try tests.sessionPickerShortcut()
        try await tests.copyQueuedShortcut()
        try await tests.jumpAdjacentDayShortcut()
        try await tests.copyRoleOverviewShortcut()
        try tests.resetPaneWidthsShortcut()
        try tests.unbindCurrentSessionShortcut()
        try tests.exportRoleConfigShortcut()
        try await tests.copyProjectOverviewShortcut()
        try tests.copyAllProjectsOverviewShortcut()
        try tests.exportAllProjectsOverviewShortcut()
        try await tests.jumpRunningShortcut()
        try tests.clearCurrentDraftShortcut()
        try tests.copyProjectPendingShortcut()
        try tests.reviewProjectPendingShortcut()
        try tests.jumpDraftShortcut()
        try tests.copyAllPendingShortcut()
        try await tests.jumpCancelledShortcut()
        try await tests.copyTurnStatsShortcut()
        try await tests.copyRecentTurnsShortcut()
        try await tests.exportRecentTurnsShortcut()
        try await tests.copyProjectRecentTurnsShortcut()
        try await tests.exportProjectRecentTurnsShortcut()
        try await tests.copyAllRecentTurnsShortcut()
        try await tests.exportAllRecentTurnsShortcut()
        try await tests.copyProjectTurnStatsShortcut()
        try await tests.exportProjectTurnStatsShortcut()
        try await tests.copyAllTurnStatsShortcut()
        try await tests.exportAllTurnStatsShortcut()
        try await tests.copyAllAttachmentsShortcut()
        try await tests.exportAllAttachmentsShortcut()
        try tests.exportProjectOverviewShortcut()
        try await tests.copyAllStarredShortcut()
        try await tests.copyProjectStarredShortcut()
        try await tests.exportProjectStarredShortcut()
        try await tests.copyRoleStarredShortcut()
        try await tests.exportRoleStarredShortcut()
        try tests.exportAllTemplatesShortcut()
        try tests.exportShortcutsShortcut()
        try await tests.copyRoleAttachmentsShortcut()
        try await tests.exportRoleAttachmentsShortcut()
        try await tests.copyProjectAttachmentsShortcut()
        try await tests.jumpStarredRoleShortcut()
        try await tests.jumpAttachmentRoleShortcut()
        try await tests.exportProjectAttachmentsShortcut()
        try tests.copyHandoffRecordsShortcut()
        try tests.copyAllHandoffRecordsShortcut()
        try tests.exportAllHandoffRecordsShortcut()
        try tests.jumpOverdueRoleShortcut()
        try tests.copyRolePendingShortcut()
        try tests.exportRolePendingShortcut()
        try tests.copyRoleHandoffRecordsShortcut()
        try tests.exportRoleHandoffRecordsShortcut()
        try tests.reviewNextOverdueCardShortcut()
        try tests.copyAllOverduePendingShortcut()
        try tests.exportAllOverduePendingShortcut()
        try tests.copyProjectOverduePendingShortcut()
        try tests.exportProjectOverduePendingShortcut()
        try tests.reviewProjectOverdueCardShortcut()
        try tests.copyRoleOverduePendingShortcut()
        try tests.exportRoleOverduePendingShortcut()
        try tests.copyAllUncheckedAcceptanceShortcut()
        try tests.exportAllUncheckedAcceptanceShortcut()
        try tests.copyProjectUncheckedAcceptanceShortcut()
        try tests.exportProjectUncheckedAcceptanceShortcut()
        try tests.copyRoleUncheckedAcceptanceShortcut()
        try tests.exportRoleUncheckedAcceptanceShortcut()
        try tests.reviewNextUncheckedAcceptanceCardShortcut()
        try tests.copyAllNotedPendingShortcut()
        try tests.exportAllNotedPendingShortcut()
        try tests.copyProjectNotedPendingShortcut()
        try tests.exportProjectNotedPendingShortcut()
        try tests.copyRoleNotedPendingShortcut()
        try tests.exportRoleNotedPendingShortcut()
        try tests.reviewNextNotedCardShortcut()
        try tests.reviewProjectNextNotedCardShortcut()
        try tests.copyAllAttachmentPendingShortcut()
        try tests.exportAllAttachmentPendingShortcut()
        try tests.copyProjectAttachmentPendingShortcut()
        try tests.exportProjectAttachmentPendingShortcut()
        try tests.copyRoleAttachmentPendingShortcut()
        try tests.exportRoleAttachmentPendingShortcut()
        try tests.reviewNextAttachmentCardShortcut()
        try tests.reviewProjectNextAttachmentCardShortcut()
        try tests.jumpNextNotedRoleShortcut()
        try tests.jumpPreviousNotedRoleShortcut()
        try tests.jumpNextUncheckedRoleShortcut()
        try tests.jumpPreviousUncheckedRoleShortcut()
        try tests.jumpNextAttachmentPendingRoleShortcut()
        try tests.jumpPreviousAttachmentPendingRoleShortcut()
        try tests.jumpNextPinnedRoleShortcut()
        try tests.jumpPreviousPinnedRoleShortcut()
        try tests.jumpNextArchivedRoleShortcut()
        try tests.jumpPreviousArchivedRoleShortcut()
        try tests.jumpNextBranchNoteRoleShortcut()
        try tests.jumpPreviousBranchNoteRoleShortcut()
        try await tests.jumpNextCancelledRoleShortcut()
        try await tests.jumpPreviousCancelledRoleShortcut()
        try tests.jumpNextBoundSessionRoleShortcut()
        try tests.jumpPreviousBoundSessionRoleShortcut()
        try await tests.jumpNextQueuedRoleShortcut()
        try await tests.jumpPreviousQueuedRoleShortcut()
        try await tests.jumpNextFailedTurnRoleShortcut()
        try await tests.jumpPreviousFailedTurnRoleShortcut()
        try tests.jumpNextRequirementRoleShortcut()
        try tests.jumpPreviousRequirementRoleShortcut()
        try await tests.jumpNextEmptyConversationRoleShortcut()
        try await tests.jumpPreviousEmptyConversationRoleShortcut()
        try tests.jumpNextDeveloperRoleShortcut()
        try tests.jumpPreviousDeveloperRoleShortcut()
        try tests.jumpNextTesterRoleShortcut()
        try tests.jumpPreviousTesterRoleShortcut()
        try tests.reviewProjectNextUncheckedAcceptanceCardShortcut()
        try tests.copyDiagnosticsShortcut()
        try tests.exportDiagnosticsShortcut()
        try tests.copyRolePromptShortcut()
        try tests.jumpPendingRoleShortcut()
        try tests.jumpNextBusinessRoleShortcut()
        try tests.jumpPreviousBusinessRoleShortcut()
        try tests.jumpNextFixerRoleShortcut()
        try tests.jumpPreviousFixerRoleShortcut()
        try tests.jumpNextClaudeRoleShortcut()
        try tests.jumpPreviousClaudeRoleShortcut()
        try tests.jumpNextCodexRoleShortcut()
        try tests.jumpPreviousCodexRoleShortcut()
        try tests.jumpNextCompatibleRoleShortcut()
        try tests.jumpPreviousCompatibleRoleShortcut()
        try await tests.jumpAwaitingRoleShortcut()
        try await tests.exportAllStarredShortcut()
        try tests.exportAllPendingShortcut()
        try tests.exportProjectPendingShortcut()
        try tests.copyAllTemplatesShortcut()
        try tests.copyShortcutsShortcut()
        try tests.messageDaysJumpTargetsListDays()
        try tests.dayCollapseTogglesExceptToday()
        try tests.dayCollapseCollapseAllExcludesToday()
        try tests.dayCollapseExpandsJumpTargetDay()
        try tests.dayCollapsePersistsAcrossRestarts()
        try tests.messageClockStringShowsTime()
        try tests.messageFullTimeStringShowsDateAndTime()
        try tests.roleStatusRunningAwaitingIdle()
        try tests.roleStatusAwaitingReturnSince()
        try tests.cardFilterCountsPerStatus()
        try tests.cardFilterAppliesOverdue()
        try tests.messageSpeakerFilterApplies()
        try tests.projectNoteIsSavedWithProject()
        try tests.messageFoldNeedsFoldAndPreview()
        try tests.messageFoldPreviewHardCutsLongParagraph()
        try tests.messageFoldPreviewClosesCodeFence()
        try tests.messageFoldAnyNeedsFold()
        try tests.cardOverdueCountsPendingOlderThanADay()
        try tests.cardOverdueFlagsSingleCard()
        try tests.cardGroupingGroupsByTargetInOrder()
        try tests.cardGroupingGroupsByStatusInOrder()
        try tests.adapterDiagnosticsKeepsRecentEntries()
        try tests.adapterDiagnosticsFiltersBySource()
        try tests.adapterDiagnosticsFiltersByKeyword()
        try tests.adapterDiagnosticsHasActiveFilterDetectsSource()
        try tests.diagnosticExportTextAndFilename()
        try tests.projectAdjacentIndexWrapsAround()
        try tests.projectSwitchShortcutsMoveBetweenProjects()
        try tests.selectProjectByNumberJumpsAndIgnoresOutOfRange()
        try tests.selectAdjacentRoleCyclesSidebarOrder()
        try tests.conversationStartersForEachRole()
        try await tests.turnFailureStaysVisibleUntilRetry()
        try tests.roleSearchFiltersByNameModelNote()
        try tests.messageCopyStripsInlineFormatting()
        try tests.messageCopyStripsBlocks()
        try tests.recentProjectsRecordAndLoad()
        try await tests.deleteRoleCancelsPendingCardsAndKeepsSent()
        try await tests.deleteRoleBlocksWhileCardIsSending()
        try tests.deleteProjectSwitchesToRemainingProject()
        try tests.projectOrderingMovesAndPersists()
        try await tests.deleteProjectBlocksWhileRunning()
        try await tests.runningCountCountsRunningRolesInProject()
        try await tests.cancelAllTurnsStopsEveryRunningRole()
        try tests.projectDeleteMessageCountsBranchesMessagesAndCards()
        try tests.projectOverviewSummaryCounts()
        try tests.clearConversationMessageWarnsAboutStarred()
        try tests.clearMessagesKeepsArchives()
        try tests.clearMessagesKeepsStarredWhenAsked()
        try tests.cardExportMarkdownListsStatusRouteAndBrief()
        try tests.branchAttachmentsFilterSplitsImagesAndFiles()
        try tests.branchAttachmentsFilterBySender()
        try tests.branchAttachmentsSearchByName()
        try tests.cardReviewNextPendingMovesThroughPendingCards()
        try tests.cardReviewPreviousPendingWalksBack()
        try tests.turnDurationStrings()
        try await tests.turnDurationIsRecordedAfterSuccessfulTurn()
        try tests.conversationExportIncludesRelatedCards()
        try tests.conversationExportCardSectionIncludesAcceptanceAndNote()
        try tests.sendQueueCapsAtFiveAndKeepsOrder()
        try tests.sendQueueMovedReorders()
        try tests.sendQueueTextCopiesAllQueued()
        try await tests.queuedMessageSendsAfterCurrentTurnFinishes()
        try await tests.sentMessageKeepsQuoteID()
        try await tests.queuedMessageCanBeCancelledBeforeItSends()
        try await tests.queuedMessageCanBeTakenBackForEditing()
        try tests.roleStatusShowsQueuedWhenNotRunning()
        try await tests.markAllReadClearsUnreadForEveryRole()
        try await tests.markReadClearsUnreadForSingleRole()
        try await tests.markUnreadMarksLastMessageUnread()
        try tests.cardFilterAppliesSource()
        try tests.globalSearchFindsAcrossRoles()
        try tests.globalSearchSnippetTrimsAroundMatch()
        try tests.globalSearchHighlightsQueryMatches()
        try tests.conversationPDFStartsWithHeader()
        try tests.conversationPDFPaginatesLongText()
        try tests.cardLinksFindsOriginalAndResult()
        try tests.modelCycleNextWrapsAround()
        try tests.cycleModelMovesToNextModel()
        try tests.turnStatsRecordsAverageAndLongest()
        try await tests.turnStatsAreRecordedAfterSuccessfulTurn()
        try await tests.clearTurnHistoryClearsStatsAndRecords()
        try tests.cardOverdueOldestDaysForRole()
        try tests.selectedRoleRestoresAfterRestart()
        try tests.globalSearchFindsCards()
        try tests.globalSearchFindsCardsByNote()
        try tests.globalSearchFindsRolesByNote()
        try tests.globalSearchFindsRolesByProjectName()
        try tests.globalSearchFindsRolesByProjectNote()
        try tests.globalSearchRoleHitShowsPendingCount()
        try tests.globalSearchRoleHitShowsRunning()
        try tests.globalSearchRoleHitShowsUnreadCount()
        try tests.globalSearchRoleHitShowsDraft()
        try tests.globalSearchNavigationFlattensSectionsInPanelOrder()
        try tests.globalSearchKindFiltersSections()
        try tests.sessionChoiceFilterMatchesTitleDirectoryAndID()
        try tests.sessionChoiceSortedByRecency()
        try tests.sessionChoiceBoundFirstPinsCurrentBinding()
        try tests.sessionChoiceFilterByTimeRange()
        try tests.sessionChoiceHasActiveFilterDetectsTimeRange()
        try tests.composerDraftMarksUnsentText()
        try tests.recentSearchesKeepMostRecentFive()
        try tests.recentSearchesRemoveSingleTerm()
        try tests.jumpToCardSelectsTargetAndClosesSearch()
        try tests.conversationExportIncludesAttachmentList()
        try tests.modelAvailabilityWarnsWhenDisabledOrRemoved()
        try tests.modelAvailabilityBlocksSendWhenUnusable()
        try tests.pendingOverviewGroupsPendingAcrossProjects()
        try tests.pendingOverviewGroupsOverdueOnly()
        try tests.pendingOverviewGroupsFilterByQuery()
        try tests.pendingOverviewGroupsFilterByKind()
        try tests.pendingOverviewGroupsFilterByProject()
        try tests.pendingOverviewGroupsFilterByTarget()
        try tests.pendingOverviewGroupsFilterBySource()
        try tests.pendingOverviewGroupsFilterByTimeRange()
        try tests.pendingOverviewGroupsFilterNotedOnly()
        try tests.pendingOverviewGroupsFilterUncheckedAcceptanceOnly()
        try tests.pendingOverviewGroupsFilterAttachmentsOnly()
        try tests.pendingOverviewHasActiveFilterDetectsNonDefaults()
        try tests.pendingOverviewFlattenedFollowsScreenOrder()
        try tests.pendingOverviewMarkdownExportsShownCards()
        try tests.pendingOverviewOverduePreferencePersists()
        try tests.pendingOverviewSortNewestFirstReversesCards()
        try tests.pendingOverviewSectionsGroupByTargetRole()
        try tests.pendingOverviewSectionsFallbackForMissingTarget()
        try tests.pendingOverviewJumpSwitchesProjectAndOpensCard()
        try await tests.confirmCancelRestoreCardAcrossProjects()
        try tests.starredOverviewGroupsAcrossProjects()
        try tests.starredOverviewSearchFiltersByKeyword()
        try tests.starredOverviewFilterBySender()
        try tests.starredOverviewGroupsFilterByProject()
        try tests.starredOverviewGroupsFilterByRole()
        try tests.starredOverviewGroupsFilterByTimeRange()
        try tests.starredOverviewGroupsFilterAttachmentsOnly()
        try tests.starredOverviewGroupsFilterByModel()
        try tests.starredOverviewGroupsFilterCancelledOnly()
        try tests.starredOverviewHasActiveFilterDetectsNonDefaults()
        try tests.starredOverviewFlattenedFollowsScreenOrder()
        try tests.starredOverviewMarkdownExportsShownEntries()
        try tests.starredOverviewSortOldestFirstReversesEntries()
        try await tests.toggleStarredAcrossProjects()
        try await tests.clearFinishedCardsKeepsAwaitingAndSent()
        try tests.quickSwitchFiltersByNote()
        try tests.quickSwitchFiltersByProjectNote()
        try tests.quickSwitchFiltersUnreadOnly()
        try tests.quickSwitchFiltersPendingOnly()
        try tests.quickSwitchFiltersRunningOnly()
        try tests.quickSwitchFiltersDraftOnly()
        try tests.quickSwitchFiltersPinnedOnly()
        try tests.quickSwitchFiltersArchivedOnly()
        try tests.quickSwitchHasActiveOnlyFilterDetectsSwitches()
        try await tests.duplicateCardCopiesTaskAsPending()
        try tests.sendKeyPreferencePersists()
        try tests.cardGroupingSortsOldestAndNewestFirst()
        try await tests.cancelCurrentTurnStopsRunningTurn()
        try tests.dataBackupRoundTripPreservesData()
        try tests.dataBackupRestoreRejectsInvalidData()
        try tests.backupImportReplacesProjectsAndRecoversSendingCards()
        try tests.globalSearchFindsAcrossProjects()
        try tests.globalSearchFindsAttachmentsByFilename()
        try tests.globalSearchAttachmentHitShowsSnippet()
        try tests.globalSearchCardsAcrossProjects()
        try tests.jumpToMessageAcrossProjectsSwitchesProject()
        try tests.branchAttachmentMessageIDResolves()
        try tests.cardMarkdownFormatsSingleCard()
        try tests.unreadJumpFindsFirstUnread()
        try tests.nextUnreadCyclesAcrossProjects()
        try tests.previousUnreadCyclesAcrossProjects()
        try await tests.selectRoleJumpsToFirstUnread()
        try tests.roleNamingCopyNameIsUnique()
        try tests.duplicateRoleCopiesSettingsAndStartsFresh()
        try tests.attachmentSizeFormatsBytes()
        try tests.attachmentPreviewCaptionShowsNameAndSize()
        try tests.attachmentSizeDecodesFromOldData()
        try tests.attachmentDraftRecordsSize()
        try tests.conversationSearchMatchesAttachmentFilename()
        try tests.draftAttachmentSummaryAndNearLimit()
        try tests.branchAttachmentsSortedAndSummarized()
        try tests.branchAttachmentsMarkdownListsShownEntries()
        try tests.branchAttachmentsEntryHasMessageDate()
        try tests.attachmentExportUniqueNameDedupes()
        try tests.attachmentSavePreservesExistingFileOnReadFailure()
        try tests.attachmentExportPlanSkipsMissingFiles()
        try tests.attachmentFolderExpansionExpandsTopLevelFiles()
        try tests.conversationExportHTMLStructuresPage()
        try tests.conversationExportProjectMarkdown()
        try tests.cardNoteDecodesFromOldDataAndSaves()
        try tests.scrollShortcutsAreListed()
        try tests.attachmentsShortcutIsListed()
        try tests.findShortcutsAreListed()
        try tests.roleConfigTextSummarizesSettings()
        try tests.roleConfigTextFilenameSanitizesName()
        try tests.roleOverviewSummaryCounts()
        try tests.connectionTestBuildsPingRequestAndParsesReply()
        try tests.connectionTestSummaryFormatsLatency()
        try tests.deleteConnectionBlocksWhenInUseAndRemovesWhenFree()
        try tests.handoffPaneTogglePersistsInUserDefaults()
        try tests.sidebarTogglePersistsInUserDefaults()
        try tests.turnLogKeepsOnlyRecentTen()
        try tests.turnLogSummaryCountsOutcomes()
        try tests.turnLogLineCopiesOneRecord()
        try tests.turnLogTextCopiesAllRecords()
        try tests.cardTimelineTextCopiesEvents()
        try tests.turnAttentionNudgesOnlyOnNewCompletion()
        try tests.turnNotificationFindsFinishedRoles()
        try tests.turnNotificationTargetRoundTripsThroughPendingTarget()
        try tests.turnNotificationContentForSuccessAndFailure()
        try tests.turnNotificationContentIncludesProjectName()
        try tests.turnNotificationSuccessBodyShowsReplyPreview()
        try tests.turnNotificationPreferencePersists()
        try tests.turnNotificationFailureOnlyPreference()
        try await tests.recentTurnsRecordSuccessAndFailure()
        try tests.modelMenuChoicesListCurrentProviderModels()
        try tests.modelMenuChoicesForCompatibleListsConnections()
        try tests.modelMenuSwitchModelUpdatesRole()
        try tests.clearAttachmentsRemovesAllDrafts()
        try await tests.quickActionCancelFailedCard()
        try tests.messageModelDecodesFromOldData()
        try await tests.finishedTurnStampsReplyModel()
        try tests.roleLastMessageAgoText()
        try tests.globalSearchSortsNewestFirst()
        try tests.globalSearchTimeRangeFiltersHits()
        try tests.globalSearchFiltersMessagesBySender()
        try tests.globalSearchFiltersStarredOnly()
        try tests.globalSearchFiltersAttachmentsOnly()
        try tests.globalSearchFiltersCancelledOnly()
        try tests.globalSearchFiltersAttachmentsByKind()
        try tests.globalSearchFiltersMessagesByModel()
        try tests.globalSearchFiltersCardsNotedOnly()
        try tests.globalSearchFiltersCardsAttachmentsOnly()
        try tests.globalSearchFiltersCardsUncheckedAcceptanceOnly()
        try tests.globalSearchHasActiveFilterDetectsNonDefaults()
        try tests.globalSearchMarkdownExportsShownResults()
        try tests.appearancePreferenceMapsAndPersists()
        try tests.sidebarWidthClampsAndPersists()
        try tests.handoffPaneWidthClampsAndPersists()
        try tests.claudeSessionsCarryLastActive()
        print("工作流、模型、项目设置、附件与 Markdown 2892 项检查通过。")
    }

    func routesApprovedTaskAndResult() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let calls = Calls()
        let store = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            if role.kind == .business && prompt.contains("分派开发") {
                let id = try require(prompt.split(separator: "\n")
                    .first { $0.hasSuffix("：开发") }?.split(separator: " ").last?.split(separator: "：").first)
                return AgentReply(text: """
                    开发任务已拟好。
                    <relay_tasks>
                    [{"target":"\(id)","title":"落地登录","brief":"实现登录表单","acceptance":"支持键盘提交"}]
                    </relay_tasks>
                    """)
            }
            return AgentReply(text: role.kind == .developer ? "已实现，交互检查通过。" : "已核对。")
        }

        store.addProject(name: "样本项目", directory: directory.path)
        store.send("分派开发")
        try await waitForTurns(store)
        let task = try require(store.project?.cards.first)
        try check(task.status == .pending)
        try check(await calls.kinds == [.business])
        try check(!store.retryLastTurn(for: task.source))
        try check(!RelayStore(dataURL: storage).canRetry(for: task.source))

        let legacyStorage = directory.appending(path: "legacy.json")
        var legacy = store.data
        let businessIndex = try require(legacy.projects[0].roles.firstIndex { $0.id == task.source })
        legacy.projects[0].roles[businessIndex].messages[0].allowsRegeneration = nil
        try JSONEncoder().encode(legacy).write(to: legacyStorage)
        try check(!RelayStore(dataURL: legacyStorage).canRetry(for: task.source))
        try check(store.project?.cards.count == 1)

        store.confirmCard(task.id)
        store.confirmCard(task.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .sent)
        let result = try require(store.project?.cards.last)
        try check(result.kind == .result)
        try check(result.status == .pending)
        try check(result.brief == "已实现，交互检查通过。")
        try check(await calls.kinds == [.business, .developer])

        store.confirmCard(result.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .returned)
        try check(store.project?.cards.last?.status == .sent)
        try check(await calls.kinds == [.business, .developer, .business])

        let reopened = RelayStore(dataURL: storage)
        try check(reopened.project?.cards.first?.status == .returned)
    }

    func sendsRequirementToBusinessAndArchivesIt() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let calls = Calls()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            return AgentReply(text: "已合并 PRD。")
        }
        store.addProject(name: "样本项目", directory: directory.path)
        store.addRole(kind: .requirement, name: "登录改造")
        let requirement = try require(store.role)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: requirement.id, target: developer.id, title: "合并需求", brief: "docs/login.md", kind: .requirements))
        try check(store.project?.cards.isEmpty == true)
        store.saveCard(RelayCard(source: requirement.id, target: business.id, title: "合并需求", brief: "docs/login.md", kind: .requirements))
        let card = try require(store.project?.cards.first)
        try check(await calls.kinds.isEmpty)
        store.confirmCard(card.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .returned)
        try check(await calls.kinds == [.business])
        store.archiveRole(requirement.id)
        try check(store.role?.archived == true)
        try check(store.project?.cards.first?.detail == "已合并 PRD。")
    }

    func gitBranchReadsHeadAndWorktreePointer() throws {
        // 项目 Git 分支：只读 .git/HEAD，不调 git 命令；worktree 的 .git 是
        // 个写着 gitdir 的文本文件，要跟过去再读；HEAD 已分离时取短哈希；
        // 不是仓库、内容读不懂时返回 nil、不显示。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        try check(GitBranch.current(in: directory.path) == nil)
        let dotGit = directory.appending(path: ".git")
        try FileManager.default.createDirectory(at: dotGit, withIntermediateDirectories: true)
        try "ref: refs/heads/feature/login\n".write(to: dotGit.appending(path: "HEAD"), atomically: true, encoding: .utf8)
        try check(GitBranch.current(in: directory.path) == "feature/login")
        try "abcdef1234567890abcdef1234567890abcdef12\n".write(to: dotGit.appending(path: "HEAD"), atomically: true, encoding: .utf8)
        try check(GitBranch.current(in: directory.path) == "abcdef1")
        try "hello\n".write(to: dotGit.appending(path: "HEAD"), atomically: true, encoding: .utf8)
        try check(GitBranch.current(in: directory.path) == nil)
        // worktree：.git 文件指到另一个目录的 gitdir。
        try FileManager.default.removeItem(at: dotGit)
        let gitDir = directory.appending(path: "real-git")
        try FileManager.default.createDirectory(at: gitDir, withIntermediateDirectories: true)
        try "ref: refs/heads/dev\n".write(to: gitDir.appending(path: "HEAD"), atomically: true, encoding: .utf8)
        try "gitdir: \(gitDir.path)\n".write(to: dotGit, atomically: true, encoding: .utf8)
        try check(GitBranch.current(in: directory.path) == "dev")
    }

    func projectDirectoryExistsChecksFolder() throws {
        // 工作目录不存在警告：目录被移动或删掉、或者填的是个文件时，
        // 侧边栏先写一句警告，不用等发送轮次时才报错。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        try check(ProjectDirectory.exists(directory.path) == true)
        try check(ProjectDirectory.exists(directory.appending(path: "不存在").path) == false)
        let file = directory.appending(path: "文件.txt")
        try "内容".write(to: file, atomically: true, encoding: .utf8)
        try check(ProjectDirectory.exists(file.path) == false)
        try check(ProjectDirectory.exists("") == false)
    }

    func archiveRoleWorksForDeveloperAndBlocksBusiness() throws {
        // 归档分支不只限子需求/改 Bug：做完的开发分支也能收进“已归档”，
        // 不用删掉历史；主业务不能归档；还有待确认卡时归档被拦住并报错。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id, title: "落地登录", brief: "实现登录表单"))
        store.archiveRole(developer.id)
        try check(store.project?.role(developer.id)?.archived == false)
        try check(store.errorMessage?.contains("待确认") == true)
        store.errorMessage = nil
        let card = try require(store.project?.cards.first)
        store.cancelCard(card.id)
        store.archiveRole(developer.id)
        try check(store.project?.role(developer.id)?.archived == true)
        store.restoreRole(developer.id)
        try check(store.project?.role(developer.id)?.archived == false)
        store.archiveRole(business.id)
        try check(store.project?.business?.archived == false)
    }

    func requiresExplicitReviewAfterAnUncertainSend() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let calls = Calls()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            throw PartiallySent(message: "连接在确认前中断", sessionID: "native-session")
        }
        store.addProject(name: "样本项目", directory: directory.path)
        let project = try require(store.project)
        let source = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: source.id, target: developer.id, title: "开发", brief: "执行开发任务"))
        let card = try require(store.project?.cards.first)
        store.confirmCard(card.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .uncertain)
        try check(store.project?.role(developer.id)?.sessionID == "native-session")
        store.confirmCard(card.id)
        try check(await calls.kinds == [.developer])
        store.resolveUncertainCard(card.id, delivered: false)
        try check(store.project?.cards.first?.status == .pending)
        try check(await calls.kinds == [.developer])
    }

    func recoversUnfinishedCardWithoutSendingAgain() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        var project = RelayProject(name: "样本项目", directory: directory.path)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let card = RelayCard(source: business.id, target: developer.id, title: "开发", brief: "执行开发任务", status: .sending)
        project.cards = [card]
        try JSONEncoder().encode(RelayData(projects: [project], lastProject: project.id)).write(to: storage)

        let calls = Calls()
        let reopened = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            return AgentReply(text: "测试不应发送。")
        }
        try check(reopened.project?.cards.first?.status == .uncertain)
        reopened.confirmCard(card.id)
        try check(await calls.kinds.isEmpty)
    }

    func usesTheEnabledModelCatalog() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let calls = ModelCalls()
        let store = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role, prompt: prompt)
            return AgentReply(text: "收到。")
        }
        var connection = ModelConnection(
            name: "测试网关", endpoint: "http://127.0.0.1:8081/v1",
            discoveredModels: ["model-a", "model-b", "model-c"], enabledModels: ["model-a", "model-b"]
        )
        try store.saveConnection(connection, key: "")
        store.addProject(name: "样本项目", directory: directory.path)
        var business = try require(store.role)
        var developer = try require(store.project?.roles.first { $0.kind == .developer })
        for var role in [business, developer] {
            role.provider = .compatible
            role.modelConnectionID = connection.id
            role.model = role.kind == .business ? "model-a" : "model-b"
            try check(store.saveRole(role))
        }
        business = try require(store.project?.role(business.id))
        developer = try require(store.project?.role(developer.id))
        store.send("梳理本期需求")
        try await waitForTurns(store)
        let request = try require(await calls.requests.first)
        try check(request.role.model == "model-a")
        try check(request.role.endpoint == connection.endpoint)
        try check(request.role.modelConnectionID == connection.id)
        try check(request.prompt.contains("只修改主 PRD 和业务文档"))
        try check(request.prompt.contains(".devrelay/"))
        try check(store.role?.endpoint.isEmpty == true)

        let card = RelayCard(source: business.id, target: developer.id, title: "实现", brief: "实施已确认任务")
        store.saveCard(card)
        connection.enabledModels = ["model-a"]
        try store.saveConnection(connection, key: "")
        store.confirmCard(card.id)
        try check(store.project?.cards.first?.status == .pending)
        try check(store.errorMessage?.contains("已停用") == true)
        try check(await calls.requests.count == 1)
        store.errorMessage = nil
        connection.enabledModels.append("model-b")
        try store.saveConnection(connection, key: "")
        store.confirmCard(card.id)
        try await waitForTurns(store)
        let delivery = try require(await calls.requests.last)
        try check(delivery.role.model == "model-b")
        try check(delivery.role.modelConnectionID == connection.id)
        try check(delivery.prompt.contains("维护开发文档"))

        let reopened = RelayStore(dataURL: storage)
        try check(reopened.modelCatalog.connection(connection.id)?.enabledModels == ["model-a", "model-b"])
        try check(reopened.project?.role(business.id)?.messages.count == 2)
        try check(reopened.project?.role(developer.id)?.messages.count == 2)
    }

    func migratesExistingModelsAndRolePrompts() throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        var project = RelayProject(name: "旧项目", directory: directory.path)
        var business = try require(project.business)
        business.instructions = RoleKind.business.legacyInstructions
        business.provider = .compatible
        business.endpoint = "http://localhost:8080/v1"
        business.model = "legacy-model"
        business.messages = [RelayMessage(isUser: true, text: "保留当前对话")]
        business.conversationArchives = ["compatible:\(business.endpoint)|older-model": [
            RelayMessage(isUser: false, text: "保留旧对话")
        ]]
        var developer = try require(project.roles.first { $0.kind == .developer })
        developer.instructions = "项目自定义开发规范"
        developer.model = "native-model"
        project.roles = [business, developer]
        try JSONEncoder().encode(RelayData(projects: [project], lastProject: project.id)).write(to: storage)

        let store = RelayStore(dataURL: storage)
        let migrated = try require(store.project?.business)
        var connection = try require(store.modelCatalog.connection(migrated.modelConnectionID))
        try check(connection.id == business.id)
        try check(connection.endpoint == business.endpoint)
        try check(connection.enabledModels == ["legacy-model"])
        try check(migrated.instructions == RoleKind.business.instructions)
        try check(migrated.messages.first?.text == "保留当前对话")
        try check(store.project?.role(developer.id)?.instructions == developer.instructions)
        try check(store.modelCatalog.models(for: .codex) == ["native-model"])

        connection.enabledModels.append("older-model")
        try store.saveConnection(connection, key: "")
        var role = migrated
        role.model = "older-model"
        try check(store.saveRole(role))
        try check(store.role?.messages.first?.text == "保留旧对话")
        role.model = "legacy-model"
        try check(store.saveRole(role))
        try check(store.role?.messages.first?.text == "保留当前对话")
    }

    func mentionsCreateCardsBeforeSending() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let calls = Calls()
        let store = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            // 开发角色的 @提及也先由当前 AI 理解请求，再用 <relay_tasks> 生成待确认卡。
            try check(prompt.contains("交接意向"))
            guard prompt.contains("核对退款规则") else {
                return AgentReply(text: "请补充要交给所提及会话的内容。")
            }
            let fixerID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：改 Bug") }?.dropFirst(2).split(separator: "：").first)
            let testerID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：测试") }?.dropFirst(2).split(separator: "：").first)
            return AgentReply(text: """
                已确认要核对退款规则。
                <relay_tasks>
                [{"target":"\(fixerID)","title":"核对退款规则","brief":"核对退款规则","acceptance":""},
                 {"target":"\(testerID)","title":"核对退款规则","brief":"核对退款规则","acceptance":""}]
                </relay_tasks>
                """)
        }
        store.addProject(name: "示例", directory: directory.path)
        let source = try require(store.project?.roles.first { $0.kind == .developer })
        store.addRole(kind: .fixer, name: "改 Bug")
        store.selectRole(source.id)
        let project = try require(store.project)
        let recipients = ConversationMentions.eligible(in: project, excluding: source.id)
        let partial = "🧪请 @改 B"
        let query = try require(ConversationMentions.query(
            in: partial, at: NSRange(location: partial.utf16.count, length: 0), recipients: recipients
        ))
        try check(query.recipients.map(\.name) == ["改 Bug"])
        try check(query.range.location == "🧪请 ".utf16.count)
        try check(ConversationMentions.handoff(in: "team@开发.example", recipients: recipients).targetIDs.isEmpty)
        try check(store.send("@测试"))
        try await waitForTurns(store)
        try check(store.project?.cards.isEmpty == true)
        try check(await calls.kinds == [.developer])
        store.errorMessage = nil

        try check(store.send("@改 Bug @测试 @测试：核对退款规则"))
        // @提及没有直接建卡，而是先走了一轮开发角色的 AI。
        try check(store.project?.cards.isEmpty == true)
        try await waitForTurns(store)
        let cards = try require(store.project?.cards)
        try check(cards.count == 2)
        try check(cards.allSatisfy { $0.source == source.id && $0.status == .pending && $0.brief == "核对退款规则" })
        try check(await calls.kinds == [.developer, .developer])
        try check(store.role?.messages.last?.text == "已确认要核对退款规则。")
        try check(store.role?.messages.count == 4)

        try store.saveNativeModels(["native-model"], for: .codex)
        store.switchModel(ModelSelection(model: "native-model"), for: source.id)
        try check(store.role?.messages.count == 4)
        let reopened = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            return AgentReply(text: "已核对。")
        }
        reopened.confirmCard(cards[0].id)
        try await waitForTurns(reopened)
        try check(await calls.kinds == [.developer, .developer, .fixer])
        try check(reopened.project?.cards.first?.status == .sent)
    }

    func usesTheProjectDirectoryAndQuickModel() async throws {
        let directory = try fixture()
        let nextDirectory = directory.appending(path: "next")
        try FileManager.default.createDirectory(at: nextDirectory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appending(path: "local.json")
        let initial = RelayStore(dataURL: file)
        initial.addProject(name: "项目", directory: directory.path)
        let project = try require(initial.project)
        var legacy = try require(JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any])
        var projects = try require(legacy["projects"] as? [[String: Any]])
        var roles = try require(projects[0]["roles"] as? [[String: Any]])
        roles[0]["workspace"] = "/legacy/role-only-directory"
        projects[0]["roles"] = roles
        legacy["projects"] = projects
        try JSONSerialization.data(withJSONObject: legacy).write(to: file)

        let calls = ModelCalls()
        let store = RelayStore(dataURL: file) { role, cwd, prompt, _, _ in
            await calls.record(role, directory: cwd, prompt: prompt)
            return AgentReply(text: "已核对。")
        }
        let source = try require(store.role)
        try store.saveNativeModels(["second-model"], for: .codex)
        store.switchModel(ModelSelection(model: "second-model"), for: source.id)
        try check(store.role?.model == "second-model")
        try check(store.send("核对原目录"))
        try await waitForTurns(store)
        try check(await calls.requests.first?.directory == project.directory)
        try check(store.saveProject(project.id, name: project.name, directory: nextDirectory.path))
        try check(store.send("核对新目录"))
        try await waitForTurns(store)
        let request = try require(await calls.requests.last)
        try check(request.directory == nextDirectory.resolvingSymlinksInPath().path)
        try check(request.role.model == "second-model")
        try check(request.prompt.contains("工作目录：\(request.directory)"))
        try check(store.role?.messages.count == 4)
    }

    func sendsAttachmentFromItsLocalSnapshot() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appending(path: "workspace.json")
        let original = directory.appending(path: "退款规则.txt")
        try Data("结账后十分钟内可取消".utf8).write(to: original)
        let calls = AttachmentCalls()
        let store = RelayStore(dataURL: file) { _, _, prompt, files, _ in
            try await calls.record(prompt, files: files)
            if await calls.requests.count == 1 { throw RelayError("接入暂时失败。") }
            return AgentReply(text: "已读取退款规则。")
        }
        store.addProject(name: "附件样本", directory: directory.path)
        let role = try require(store.role)
        try store.addAttachment(to: role.id) { try AttachmentDraft(file: original) }
        try FileManager.default.removeItem(at: original)
        try check(store.send(""))
        try await waitForTurns(store)
        try check(store.attachmentDrafts[role.id]?.count == 1)
        // 用户消息发送后立即写入，AI 失败时也保留；只有 AI 回复尚未追加。
        try check(store.role?.messages.count == 1)
        try check(store.role?.messages.first?.isUser == true)

        try check(store.send(""))
        try await waitForTurns(store)
        let request = try require(await calls.requests.last)
        try check(request.prompt.contains("请查看附件。") && request.prompt.contains("退款规则.txt"))
        try check(request.contents == ["结账后十分钟内可取消"])
        try check(store.attachmentDrafts[role.id]?.isEmpty == true)
        try check(store.role?.messages.count == 3)

        let reopened = RelayStore(dataURL: file) { _, _, prompt, files, _ in
            try await calls.record(prompt, files: files)
            return AgentReply(text: "再次读取退款规则。")
        }
        let attachment = try require(reopened.role?.messages.first?.attachments?.first)
        let saved = try require(reopened.attachmentURL(attachment))
        try check(try String(contentsOf: saved, encoding: .utf8) == request.contents.first)
        try check(reopened.retryLastTurn(for: role.id))
        try await waitForTurns(reopened)
        let repeated = try require(await calls.requests.last)
        try check(repeated.contents == request.contents)
    }

    func clearAttachmentsRemovesAllDrafts() throws {
        // 草稿附件一键清空：贴了两张以上时点“全部移除”，草稿全清掉；
        // 别的分支的草稿不受影响。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "收到。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        try store.addAttachment(to: business.id) { try AttachmentDraft(name: "a.txt", data: Data("a".utf8)) }
        try store.addAttachment(to: business.id) { try AttachmentDraft(name: "b.txt", data: Data("b".utf8)) }
        try store.addAttachment(to: developer.id) { try AttachmentDraft(name: "c.txt", data: Data("c".utf8)) }
        try check(store.attachmentDrafts[business.id]?.count == 2)
        store.clearAttachments(for: business.id)
        try check(store.attachmentDrafts[business.id] == nil)
        try check(store.attachmentDrafts[developer.id]?.count == 1)
    }

    func attachesFilesToAMentionUntilApproval() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appending(path: "workspace.json")
        let calls = Calls()
        let store = RelayStore(dataURL: file) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            // 开发角色的 @提及也先由当前 AI 理解请求，再用 <relay_tasks> 生成待确认卡。
            try check(prompt.contains("交接意向"))
            let testerID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：测试") }?.split(separator: " ").last?.split(separator: "：").first)
            let businessID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：主业务") }?.split(separator: " ").last?.split(separator: "：").first)
            return AgentReply(text: """
                已按附件整理交接。
                <relay_tasks>
                [{"target":"\(testerID)","title":"核对附件","brief":"按验收.md 核对","acceptance":"验收通过"},
                 {"target":"\(businessID)","title":"核对附件","brief":"按验收.md 核对","acceptance":"验收通过"}]
                </relay_tasks>
                """)
        }
        store.addProject(name: "交接附件样本", directory: directory.path)
        // 附件随 AI 生成的卡带上，卡仍需确认后才发送。
        let role = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(role.id)
        try store.addAttachment(to: role.id) { try AttachmentDraft(name: "验收.md", data: Data("验收条件".utf8)) }
        try check(store.send("@测试 @主业务"))
        // @提及没有直接建卡，而是先走了一轮开发角色的 AI。
        try check(store.project?.cards.isEmpty == true)
        try await waitForTurns(store)
        try check(await calls.kinds == [.developer])
        let cards = try require(store.project?.cards)
        try check(cards.count == 2 && cards.allSatisfy { $0.status == .pending && $0.attachments?.count == 1 })
        try check(store.role?.messages.first(where: \.isUser)?.attachments?.first?.name == "验收.md")

        let attachmentCalls = AttachmentCalls()
        let reopened = RelayStore(dataURL: file) { _, _, prompt, files, _ in
            try await attachmentCalls.record(prompt, files: files)
            return AgentReply(text: "附件确认有效。")
        }
        try check(await attachmentCalls.requests.isEmpty)
        reopened.confirmCard(cards[0].id)
        try await waitForTurns(reopened)
        try check(await attachmentCalls.requests.first?.contents == ["验收条件"])
        try check(reopened.project?.role(cards[0].target)?.messages.first?.attachments?.first?.name == "验收.md")
        try check(reopened.project?.cards.dropFirst().first?.status == .pending)
    }

    func rendersMarkdownFromConversationHistory() throws {
        let source = """
        # 验收记录

        第一行
        第二行含 **重点** 和 [参考](https://example.com)。

        3. 运行测试
           - [x] 登录
           - [ ] 退款

        > 查看运行记录

        ```swift
        print("完成")
        ```

        | 分支 | 结果 |
        | :--- | ---: |
        | 测试 | `42` |
        """
        let message = RelayMessage(isUser: false, text: source)
        let saved = try JSONEncoder().encode(message)
        let restored = try JSONDecoder().decode(RelayMessage.self, from: saved)
        let blocks = MessageMarkdown.parse(restored.text)
        try check(blocks.count == 6)
        try check(blocks[0].kind == .header(level: 1) && String(blocks[0].text.characters) == "验收记录")
        try check(String(blocks[1].text.characters).hasPrefix("第一行\n第二行"))
        try check(blocks[1].text.runs.contains { $0.inlinePresentationIntent?.contains(.stronglyEmphasized) == true })
        try check(blocks[1].text.runs.contains { $0.link?.host == "example.com" })
        let firstItem = try require(blocks[2].children.first)
        try check(firstItem.kind == .listItem(ordinal: 3))
        try check(firstItem.children.last?.children.map(\.taskCompleted) == [true, false])
        try check(blocks[3].kind == .blockQuote)
        try check(blocks[4].kind == .codeBlock(languageHint: "swift"))
        try check(String(blocks[4].text.characters) == "print(\"完成\")\n")
        try check(blocks[5].children.map { $0.children.count } == [2, 2])
        try check(MessageMarkdown.webLink(URL(string: "file:///tmp/附件")!) == nil)
    }

    func userMessageAppearsBeforeReply() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "已核对。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.send("先显示这条"))
        // 发送后、AI 回完前，用户消息已在对话里。
        try check(store.role?.messages.count == 1)
        try check(store.role?.messages.first?.isUser == true)
        try check(store.role?.messages.first?.text == "先显示这条")
        try await waitForTurns(store)
        try check(store.role?.messages.count == 2)
        try check(store.role?.messages.last?.isUser == false)
        try check(store.role?.messages.last?.text == "已核对。")
    }

    func mentionsAskAIBeforeCreatingCards() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let calls = Calls()
        let store = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            try check(prompt.contains("第一阶段"))
            try check(prompt.contains("交接意向"))
            let id = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：开发") }?.split(separator: " ").last?.split(separator: "：").first)
            return AgentReply(text: """
                第一阶段是登录改造，已查 PRD。
                <relay_tasks>
                [{"target":"\(id)","title":"实施 PRD 第一阶段：登录","brief":"按 PRD 第一阶段实施登录表单，支持键盘提交","acceptance":"支持键盘提交"}]
                </relay_tasks>
                """)
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        try store.addAttachment(to: role.id) { try AttachmentDraft(name: "验收.md", data: Data("验收条件".utf8)) }
        try check(store.send("第一阶段发送给@开发"))
        // @提及没有直接建卡，而是先走了一轮主业务 AI。
        try check(store.project?.cards.isEmpty == true)
        try await waitForTurns(store)
        try check(await calls.kinds == [.business])
        let card = try require(store.project?.cards.first)
        try check(store.project?.cards.count == 1)
        try check(card.status == .pending)
        try check(card.title == "实施 PRD 第一阶段：登录")
        try check(card.brief == "按 PRD 第一阶段实施登录表单，支持键盘提交")
        try check(card.acceptance == "支持键盘提交")
        try check(card.attachments?.first?.name == "验收.md")
        try check(store.role?.messages.last?.text == "第一阶段是登录改造，已查 PRD。")
    }

    func activityIsStoredWithReply() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in
            AgentReply(text: "已完成。", activity: ["思考：先看 PRD", "执行命令：npm test"])
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.send("做完发我"))
        try await waitForTurns(store)
        try check(store.role?.messages.count == 2)
        try check(store.role?.messages.last?.activity == ["思考：先看 PRD", "执行命令：npm test"])
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.role?.messages.last?.activity == ["思考：先看 PRD", "执行命令：npm test"])
    }

    func mentionsAskAIForEveryRole() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let calls = Calls()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            // 测试角色的 @提及也先由当前 AI 理解请求，再用 <relay_tasks> 生成待确认卡。
            try check(prompt.contains("交接意向"))
            let developerID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：开发") }?.split(separator: " ").last?.split(separator: "：").first)
            return AgentReply(text: """
                已查到登录模块的回归范围。
                <relay_tasks>
                [{"target":"\(developerID)","title":"回归登录模块","brief":"按回归范围验证登录模块","acceptance":"登录回归通过"}]
                </relay_tasks>
                """)
        }
        store.addProject(name: "示例", directory: directory.path)
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        store.selectRole(tester.id)
        try check(store.send("登录回归发给@开发"))
        try check(store.project?.cards.isEmpty == true)
        try await waitForTurns(store)
        try check(await calls.kinds == [.tester])
        let card = try require(store.project?.cards.first)
        try check(card.status == .pending)
        try check(card.title == "回归登录模块")
        try check(card.brief == "按回归范围验证登录模块")
        try check(card.acceptance == "登录回归通过")
    }

    func toolActivityFromRealCalls() throws {
        // Claude：stream-json 里 assistant 事件的 tool_use 是真实工具调用。
        let claude = """
            {"type":"system","subtype":"init","session_id":"00000000-0000-0000-0000-000000000000"}
            {"type":"assistant","message":{"id":"msg-1","content":[{"type":"text","text":"先看登录代码。"},{"type":"tool_use","id":"toolu-1","name":"Read","input":{"file_path":"src/login.ts"}}]}}
            {"type":"assistant","message":{"id":"msg-1","content":[{"type":"text","text":"先看登录代码，再跑测试。"},{"type":"tool_use","id":"toolu-1","name":"Read","input":{"file_path":"src/login.ts"}},{"type":"tool_use","id":"toolu-2","name":"Bash","input":{"command":"npm test"}}]}}
            {"type":"assistant","message":{"id":"msg-2","content":[{"type":"text","text":"测试通过。"}]}}
            {"type":"result","result":"测试通过。","session_id":"00000000-0000-0000-0000-000000000000"}
            """.data(using: .utf8) ?? Data()
        try check(ClaudeAdapter.toolActivity(from: claude) == ["调用工具：Read", "调用工具：Bash"])
        try check(ClaudeAdapter.streamEvents(from: claude).text == "先看登录代码，再跑测试。\n\n测试通过。")
        try check(ClaudeAdapter.toolActivity(from: Data("{\"type\":\"result\",\"result\":\"ok\"}\n".utf8)).isEmpty)

        // 自配模型：SSE 事件里 delta.tool_calls 是真实工具调用；没有工具调用时不编造。
        let first = CompatibleAdapter.parseSSELine("data: {\"choices\":[{\"delta\":{\"tool_calls\":[{\"index\":0,\"id\":\"call-1\",\"function\":{\"name\":\"get_weather\",\"arguments\":\"\"}}]}}]}")
        try check(first.toolCall?.name == "get_weather")
        try check(first.content == nil)
        let second = CompatibleAdapter.parseSSELine("data: {\"choices\":[{\"delta\":{\"content\":\"今天晴。\"},\"finish_reason\":\"stop\"}]}")
        try check(second.content == "今天晴。")
        try check(second.done)
        try check(CompatibleAdapter.parseSSELine("data: [DONE]").done)
        try check(CompatibleAdapter.parseSSELine(": ping").content == nil)
        let fallback = CompatibleAdapter.parseSSELine("data: {\"choices\":[{\"message\":{\"content\":\"完整回复\"}}]}")
        try check(fallback.completion == "完整回复")
    }

    func streamingShowsPartialTextAndCancelKeepsIt() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, context in
            if await attempts.next() > 1 { return AgentReply(text: "第二条已收到。") }
            // 模拟流式：先上报一部分，再等中止。
            context.progress(AgentProgress(text: "部分回复", activity: ["思考：先看 PRD"]))
            for _ in 0..<200 {
                if context.cancellation.isCancelled { throw CancellationError() }
                try await Task.sleep(for: .milliseconds(10))
            }
            return AgentReply(text: "完整回复")
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        try check(store.send("慢慢写"))
        // 等流式进度落到主线程，再中止。
        for _ in 0..<100 {
            if store.streamingText[role.id] == "部分回复" { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.streamingText[role.id] == "部分回复")
        try check(store.turnActivity[role.id] == ["思考：先看 PRD"])
        try check(store.isRunning(role.id))
        store.cancelTurn(for: role.id)
        try await waitForTurns(store)
        try check(!store.isRunning(role.id))
        try check(store.streamingText[role.id] == nil)
        // 中止后保留已流出的部分文本和用户消息，状态恢复为可继续发送。
        try check(store.role?.messages.count == 2)
        try check(store.role?.messages.first?.isUser == true)
        try check(store.role?.messages.last?.text == "部分回复")
        try check(store.role?.messages.last?.activity == ["思考：先看 PRD"])
        try check(store.send("再发一条"))
        try await waitForTurns(store)
        try check(store.role?.messages.count == 4)
        try check(store.role?.messages.last?.text == "第二条已收到。")
    }

    func localUserMessageAppearsOnceAfterHistoryMerge() throws {
        let firstUser = RelayMessage(isUser: true, text: "你好")
        let firstReply = RelayMessage(isUser: false, text: "已核对")
        let secondUser = RelayMessage(isUser: true, text: "第二条")
        // 原生历史已有第一轮，本地刚发的第二条尚未写入原生历史：合并后只出现一次。
        let merged = ConversationMerge.merge(
            local: [firstUser, firstReply, secondUser],
            remote: [firstUser, firstReply], displayText: \.text)
        try check(merged.count == 3)
        try check(merged.map(\.text) == ["你好", "已核对", "第二条"])
        try check(merged.filter { $0.text == "第二条" }.count == 1)

        // 两次相同的提问：按文本+下一条回复匹配，不会错位或重复。
        let repeated = ConversationMerge.merge(
            local: [RelayMessage(isUser: true, text: "重复"), RelayMessage(isUser: false, text: "答一"),
                    RelayMessage(isUser: true, text: "重复"), RelayMessage(isUser: false, text: "答二")],
            remote: [RelayMessage(isUser: true, text: "重复"), RelayMessage(isUser: false, text: "答一"),
                     RelayMessage(isUser: true, text: "重复"), RelayMessage(isUser: false, text: "答二")],
            displayText: \.text)
        try check(repeated.count == 4)
        try check(repeated.map(\.text) == ["重复", "答一", "重复", "答二"])

        // 原生历史为空时直接用本地记录。
        try check(ConversationMerge.merge(local: [firstUser], remote: [], displayText: \.text).count == 1)
    }

    func historyMergeMatchesByNativeID() throws {
        // 两次文本和回复都完全相同的提问：没有 ID 时文本匹配会认错，有 nativeID 时按 ID 对上。
        let local = [
            RelayMessage(isUser: true, text: "重复", nativeID: "u1"),
            RelayMessage(isUser: false, text: "同", nativeID: "r1"),
            RelayMessage(isUser: true, text: "重复", nativeID: "u2"),
            RelayMessage(isUser: false, text: "同", nativeID: "r2"),
        ]
        let remote = [
            RelayMessage(isUser: true, text: "重复", nativeID: "u1"),
            RelayMessage(isUser: false, text: "同", nativeID: "r1"),
            RelayMessage(isUser: true, text: "重复", nativeID: "u2"),
            RelayMessage(isUser: false, text: "同", nativeID: "r2"),
        ]
        let merged = ConversationMerge.merge(local: local, remote: remote, displayText: \.text)
        try check(merged.count == 4)
        try check(merged.map(\.nativeID) == ["u1", "r1", "u2", "r2"])
        // 本地刚发的、原生历史里还没有的轮次：按 ID 对不上就追加在末尾，不丢也不重复。
        let pending = ConversationMerge.merge(
            local: local + [RelayMessage(isUser: true, text: "重复", nativeID: "u3")],
            remote: remote, displayText: \.text)
        try check(pending.count == 5)
        try check(pending.last?.nativeID == "u3")
        // 没有 nativeID 的旧数据：仍走文本+下一条回复的回退匹配。
        let localReply = RelayMessage(isUser: false, text: "已核对")
        let legacy = ConversationMerge.merge(
            local: [RelayMessage(isUser: true, text: "你好"), localReply],
            remote: [RelayMessage(isUser: true, text: "你好"), RelayMessage(isUser: false, text: "已核对", nativeID: "legacy-r")],
            displayText: \.text)
        try check(legacy.count == 2)
        try check(legacy.last?.id == localReply.id)
        try check(legacy.last?.nativeID == "legacy-r")

        let nextReply = RelayMessage(isUser: false, text: "另一轮答复", nativeID: "next-r")
        let mergedWithLaterReply = ConversationMerge.merge(
            local: [RelayMessage(isUser: true, text: "你好", attachments: []), localReply],
            remote: [RelayMessage(isUser: true, text: "你好"), nextReply], displayText: \.text)
        try check(mergedWithLaterReply.last?.id == nextReply.id)
    }

    func nativeIDsAreStampedOnFinishedTurn() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "已核对。", nativeUserID: "item-u9", nativeReplyID: "item-a9")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        let messages = try require(store.role?.messages)
        try check(messages.count == 2)
        try check(messages[0].isUser && messages[0].nativeID == "item-u9")
        try check(!messages[1].isUser && messages[1].nativeID == "item-a9")
    }

    func messageModelDecodesFromOldData() throws {
        // 旧数据没有 model 字段：解码为 nil，不显示、不编造；有 model 时照常读出来。
        let old = "{\"isUser\":false,\"text\":\"已核对。\"}".data(using: .utf8)!
        try check(JSONDecoder().decode(RelayMessage.self, from: old).model == nil)
        let stamped = "{\"isUser\":false,\"text\":\"已核对。\",\"model\":\"gpt-5\"}".data(using: .utf8)!
        try check(JSONDecoder().decode(RelayMessage.self, from: stamped).model == "gpt-5")
    }

    func finishedTurnStampsReplyModel() async throws {
        // 轮次结束时 AI 回复记下回答模型；用户消息不记模型。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "已核对。")
        }
        store.addProject(name: "示例", directory: directory.path)
        var business = try require(store.project?.business)
        business.model = "gpt-5"
        // 新建 store 的模型目录是空的，先把 gpt-5 登记进去，不然 saveRole
        // 改模型时会被 resolvedRole 拦下。
        try store.saveNativeModels(["gpt-5"], for: .codex)
        try check(store.saveRole(business))
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        let messages = try require(store.role?.messages)
        try check(messages.count == 2)
        try check(messages[0].model == nil)
        try check(messages[1].model == "gpt-5")
    }

    func cancelThenSendAgain() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, context in
            if await attempts.next() > 1 { return AgentReply(text: "第二条已收到。") }
            // 第一轮一直等，直到任务取消或中止令牌触发。
            for _ in 0..<600 {
                if context.cancellation.isCancelled || Task.isCancelled { throw CancellationError() }
                try await Task.sleep(for: .milliseconds(10))
            }
            return AgentReply(text: "不该出现。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        try check(store.send("慢慢写"))
        try await Task.sleep(for: .milliseconds(50))
        try check(store.send("再发一条"))
        store.cancelTurn(for: role.id)
        try await waitForTurns(store)
        try check(!store.isRunning(role.id))
        try check(store.streamingText[role.id] == nil)
        try check(store.role?.messages.count == 1)
        try check(store.role?.messages.first?.isUser == true)
        try check(store.queuedCount(for: role.id) == 1)
        store.resumeQueue(for: role.id)
        try await waitForTurns(store)
        try check(store.queuedCount(for: role.id) == 0)
        try check(store.role?.messages.count == 3)
        try check(store.role?.messages.last?.text == "第二条已收到。")
    }

    func cancelledCardWaitsForDeliveryCheck() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            try await Task.sleep(for: .seconds(10))
            return AgentReply(text: "已收到")
        }
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.project?.business)
        let recipient = try require(store.project?.roles.first(where: { $0.kind == .developer }))
        let card = RelayCard(source: business.id, target: recipient.id, title: "验证派单", brief: "核对登录流程")
        store.saveCard(card)
        store.confirmCard(card.id)
        try check(store.project?.cards.first?.status == .sending)
        store.cancelTurn(for: recipient.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .uncertain)
    }

    func adapterParsingIsDefensive() throws {
        // Codex：样本轮次按倒序返回，解析后按正序输出；未知类型跳过，content 字符串形态也认。
        let parsed = CodexAdapter.historyMessages(from: AdapterSamples.codexTurns)
        try check(parsed.map(\.text) == ["重复", "同", "重复", "同"])
        try check(parsed.map(\.nativeID) == ["item-u1", "item-a1", "item-u2", nil])
        // Claude：未知事件、content 字符串、缺 name 的 tool_use、坏行都跳过，不编造工具名。
        let events = ClaudeAdapter.streamEvents(from: AdapterSamples.claudeStreamJSON)
        try check(events.text == "先看登录代码，再跑测试。\n\n测试通过。")
        try check(events.toolNames == ["Read"])
        try check(ClaudeAdapter.toolActivity(from: AdapterSamples.claudeStreamJSON) == ["调用工具：Read"])
        // 自配模型：未知字段忽略，缺 content 的块返回空，坏行和非 data 行返回空，不报错。
        let lines = AdapterSamples.compatibleSSELines
        try check(CompatibleAdapter.parseSSELine(lines[0]).content == "今天")
        try check(CompatibleAdapter.parseSSELine(lines[1]).toolCall?.name == "get_weather")
        let empty = CompatibleAdapter.parseSSELine(lines[2])
        try check(empty.content == nil && empty.toolCall == nil && !empty.done)
        try check(CompatibleAdapter.parseSSELine(lines[3]).content == nil)
        try check(CompatibleAdapter.parseSSELine(lines[4]).content == nil)
        try check(CompatibleAdapter.parseSSELine(lines[5]).done)
    }

    func claudeSessionsCarryLastActive() throws {
        // 会话选择器显示最后活动时间：Claude transcript 文件的修改时间
        // 要透传到 SessionChoice，列表按最近活动排在前面。
        let config = try fixture()
        let directory = try fixture()
        defer {
            try? FileManager.default.removeItem(at: config)
            try? FileManager.default.removeItem(at: directory)
            unsetenv("CLAUDE_CONFIG_DIR")
        }
        let projects = config.appending(path: "projects/proj", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: projects, withIntermediateDirectories: true)
        let oldID = UUID().uuidString.lowercased()
        let newID = UUID().uuidString.lowercased()
        let oldURL = projects.appending(path: oldID + ".jsonl")
        let newURL = projects.appending(path: newID + ".jsonl")
        let line = "{\"type\":\"user\",\"uuid\":\"\(UUID().uuidString)\",\"cwd\":\"\(directory.path)\",\"message\":{\"content\":\"你好\"}}"
        try line.write(to: oldURL, atomically: true, encoding: .utf8)
        try line.write(to: newURL, atomically: true, encoding: .utf8)
        let now = Date()
        try FileManager.default.setAttributes([.modificationDate: now.addingTimeInterval(-3600)],
                                              ofItemAtPath: oldURL.path)
        try FileManager.default.setAttributes([.modificationDate: now], ofItemAtPath: newURL.path)
        setenv("CLAUDE_CONFIG_DIR", config.path, 1)
        let sessions = try ClaudeAdapter.sessions(directory: directory.path)
        try check(sessions.map(\.id) == [newID, oldID])
        try check(sessions[0].lastActive != nil)
        try check(sessions[1].lastActive != nil)
        try check(sessions[0].lastActive ?? .distantPast > sessions[1].lastActive ?? .distantPast)
    }

    func pendingCardCountsPerRole() throws {
        // 侧边栏角标：只数发给该分支、等审核的待确认卡；已发送、已撤销、发给别人的都不算。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "一", brief: "一"),
            RelayCard(source: business.id, target: developer.id, title: "二", brief: "二"),
            RelayCard(source: business.id, target: tester.id, title: "三", brief: "三"),
            RelayCard(source: business.id, target: developer.id, title: "四", brief: "四", status: .sent),
            RelayCard(source: business.id, target: developer.id, title: "五", brief: "五", status: .cancelled),
        ]
        try check(project.pendingCardCount(for: developer.id) == 2)
        try check(project.pendingCardCount(for: tester.id) == 1)
        try check(project.pendingCardCount(for: business.id) == 0)
    }

    func projectUnreadCountsSumRoles() throws {
        // 项目菜单角标：全项目未读消息数是各分支未读之和；旧数据缺已读数
        // （readCount 为 nil）时按全部已读算，不凭空多出未读。新分支的
        // readCount 初始是 0，所以刚加的消息先算未读，这里显式置 nil
        // 模拟旧数据。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessage("一", to: business.id, in: &project)
        addMessage("二", to: business.id, in: &project)
        addMessage("三", to: developer.id, in: &project)
        addMessage("四", to: developer.id, in: &project)
        addMessage("五", to: developer.id, in: &project)
        if var role = project.role(business.id) {
            role.readCount = nil
            project.roles.replaceByID(role)
        }
        if var role = project.role(developer.id) {
            role.readCount = nil
            project.roles.replaceByID(role)
        }
        try check(project.unreadCount == 0)
        // 主业务 2 条都没读，开发 3 条只读了 1 条，共 4 条未读。
        if var role = project.role(business.id) {
            role.readCount = 0
            project.roles.replaceByID(role)
        }
        if var role = project.role(developer.id) {
            role.readCount = 1
            project.roles.replaceByID(role)
        }
        try check(project.unreadCount == 4)
        // 主业务的 2 条都看过了，只剩开发的 2 条未读。
        if var role = project.role(business.id) {
            role.readCount = role.messages.count
            project.roles.replaceByID(role)
        }
        try check(project.unreadCount == 2)
    }

    func retryRegeneratesLastReply() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let workspace = directory.appending(path: "local.json")
        let attempts = Attempts()
        let run: @Sendable (RelayRole, String, String, [RelayInputFile], TurnContext) async throws -> AgentReply = { _, _, _, _, _ in
            let attempt = await attempts.next()
            return AgentReply(text: attempt == 1 ? "第一次。" : "第二次。", nativeUserID: "请求-\(attempt)")
        }
        let store = RelayStore(dataURL: workspace, run: run)
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        // 没有发过消息时重新生成返回 false。
        try check(!store.retryLastTurn(for: role.id))
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.role?.messages.map(\.text) == ["核对退款规则", "第一次。"])
        let reopened = RelayStore(dataURL: workspace, run: run)
        try check(reopened.retryLastTurn(for: role.id))
        try await waitForTurns(reopened)
        try check(reopened.role?.messages.map(\.text) == ["核对退款规则", "第一次。", "第二次。"])
        try check(reopened.role?.messages.first?.nativeID == "请求-1")
        var legacy = reopened.data
        legacy.projects[0].roles[0].messages[0].allowsRegeneration = nil
        try JSONEncoder().encode(legacy).write(to: workspace)
        let oldConversation = RelayStore(dataURL: workspace, run: run)
        try check(oldConversation.canRetry(for: role.id))
        legacy.projects[0].roles[0].messages[0].text = "@开发 请核对退款规则"
        try JSONEncoder().encode(legacy).write(to: workspace)
        try check(!RelayStore(dataURL: workspace, run: run).canRetry(for: role.id))
        // 执行中不能重新生成。
        try check(reopened.send("再想想"))
        try check(!reopened.retryLastTurn(for: role.id))
        try await waitForTurns(reopened)
    }

    func dataBackupKeepsPreviousSave() throws {
        // 每次保存先把上一份数据拷到 .bak：新文件写坏或下次读不出来时还能恢复。
        let first = try fixture()
        let second = try fixture()
        defer {
            try? FileManager.default.removeItem(at: first)
            try? FileManager.default.removeItem(at: second)
        }
        let storage = first.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "x") }
        store.addProject(name: "一", directory: first.path)
        try check(!FileManager.default.fileExists(atPath: storage.appendingPathExtension("bak").path))
        store.addProject(name: "二", directory: second.path)
        let backup = storage.appendingPathExtension("bak")
        try check(FileManager.default.fileExists(atPath: backup.path))
        let saved = try JSONDecoder().decode(RelayData.self, from: Data(contentsOf: backup))
        try check(saved.projects.map(\.name) == ["一"])
        try check(store.data.projects.map(\.name) == ["一", "二"])
    }

    func retryAfterFailedTurn() async throws {
        // 轮次失败后最后一条是用户消息，之前只有 AI 回复旁才有“重新生成”，失败就没地方点；
        // 现在 canRetry 为真，用户消息旁的重新生成能把同一条口令再跑一次。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            if await attempts.next() == 1 { throw RelayError("模拟失败。") }
            return AgentReply(text: "第二次好了。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.role?.messages.map(\.text) == ["核对退款规则"])
        try check(store.canRetry(for: role.id))
        try check(store.retryLastTurn(for: role.id))
        try await waitForTurns(store)
        try check(store.role?.messages.map(\.text) == ["核对退款规则", "第二次好了。"])
    }

    func sendWaitsUntilMessageCanBeSaved() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let workspace = directory.appending(path: "local.json")
        let storedWorkspace = directory.appending(path: "saved.json")
        let store = RelayStore(dataURL: workspace) { _, _, _, _, _ in AgentReply(text: "已收到") }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        try FileManager.default.moveItem(at: workspace, to: storedWorkspace)
        try FileManager.default.createDirectory(at: workspace, withIntermediateDirectories: false)
        try check(!store.send("保存后发送"))
        try check(!store.isRunning(role.id))
        try check(!store.canRetry(for: role.id))
        try check(store.role?.messages.isEmpty == true)

        try FileManager.default.removeItem(at: workspace)
        try FileManager.default.moveItem(at: storedWorkspace, to: workspace)
        try check(store.send("保存后发送"))
        try await waitForTurns(store)
        try check(store.role?.messages.map(\.text) == ["保存后发送", "已收到"])
    }

    func turnFailureStaysVisibleUntilRetry() async throws {
        // 轮次失败的原因留在对话里：只弹一次 alert 很容易错过，失败横幅要一直
        // 留到下一轮开始；重新生成成功后横幅消失。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            if await attempts.next() == 1 { throw RelayError("模拟失败。") }
            return AgentReply(text: "第二次好了。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        try check(store.send("核对退款规则"))
        try check(store.send("排队核对验收条件"))
        try await waitForTurns(store)
        try check(store.queuedCount(for: role.id) == 1)
        try check(store.lastTurnError[role.id] == "模拟失败。")
        try check(store.errorMessage == nil)
        try check(store.canRetry(for: role.id))
        try check(store.retryLastTurn(for: role.id))
        try await waitForTurns(store)
        try check(store.lastTurnError[role.id] == nil)
        try check(store.queuedCount(for: role.id) == 0)
        try check(store.role?.messages.map(\.text) == ["核对退款规则", "第二次好了。", "排队核对验收条件", "第二次好了。"])
    }

    func roleSearchFiltersByNameModelNote() throws {
        // 侧边栏分支搜索：按名字、模型或备注筛，空查询返回全部，不区分大小写。
        var developer = RelayRole(kind: .developer)
        developer.model = "gpt-5"
        developer.note = "负责登录模块"
        var tester = RelayRole(kind: .tester)
        tester.note = "负责回归"
        let roles = [RelayRole(kind: .business), developer, tester]
        try check(RoleSearch.filter(roles: roles, query: "").count == 3)
        try check(RoleSearch.filter(roles: roles, query: "开发").map(\.kind) == [.developer])
        try check(RoleSearch.filter(roles: roles, query: "GPT-5").map(\.kind) == [.developer])
        try check(RoleSearch.filter(roles: roles, query: "回归").map(\.kind) == [.tester])
        try check(RoleSearch.filter(roles: roles, query: "不存在").isEmpty)
    }

    func messageCopyStripsInlineFormatting() throws {
        // 复制纯文本：加粗、斜体、行内代码、链接都只留文字，标记去掉。
        let source = "这是 **加粗** 和 *斜体*、还有 `代码` 与 [文档](https://example.com)。"
        try check(MessageCopy.plainText(from: source) == "这是 加粗 和 斜体、还有 代码 与 文档。")
        try check(MessageCopy.plainText(from: "看 ![截图](a.png) 再说") == "看 截图 再说")
        try check(MessageCopy.plainText(from: "不成对的 * 星号留着") == "不成对的 * 星号留着")
        try check(MessageCopy.plainText(from: "结果 [OK]\n[]") == "结果 [OK]\n[]")
        try check(MessageCopy.plainText(from: "[条件 )](https://example.com) 已确认") == "条件 ) 已确认")
    }

    func messageCopyStripsBlocks() throws {
        // 复制纯文本：标题、引用、列表、代码围栏、表格分隔线只留内容。
        let source = """
            # 标题
            > 引用一句
            - 第一项
            - 第二项
            ```swift
            let a = 1
            ```
            | 姓名 | 分数 |
            | --- | --- |
            | 小明 | 90 |
            """
        let plain = MessageCopy.plainText(from: source)
        try check(plain.contains("标题"))
        try check(!plain.contains("#"))
        try check(!plain.contains(">"))
        try check(!plain.contains("```"))
        try check(!plain.contains("---"))
        try check(plain.contains("let a = 1"))
        try check(plain.contains("小明"))
    }

    func recentProjectsRecordAndLoad() throws {
        // 最近打开项目：刚用的排最前面，重复只留一份，最多 5 个，脏键跳过，
        // 不在的项目不显示。
        let first = UUID()
        let second = UUID()
        let recorded = RecentProjects.record([first, second], id: second)
        try check(recorded == [second, first])
        let capped = [UUID(), UUID(), UUID(), UUID(), UUID(), UUID()]
            .reduce([] as [UUID]) { RecentProjects.record($0, id: $1) }
        try check(capped.count == 5)
        let loaded = RecentProjects.loading(["不是UUID", first.uuidString, second.uuidString])
        try check(loaded == [first, second])
        let projects = [
            RelayProject(id: first, name: "甲项目", directory: "/tmp/a"),
            RelayProject(id: second, name: "乙项目", directory: "/tmp/b"),
        ]
        try check(RecentProjects.recentItems(projects, ids: [second, first, UUID()]).map(\.name) == ["乙项目", "甲项目"])
    }

    func awaitingCardsAreOldestFirst() throws {
        // 待处理按最老优先：审批是先来先办的队列，最老的卡不能沉底；记录仍按最新优先。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let now = Date()
        var old = RelayCard(source: business.id, target: developer.id, title: "老卡", brief: "老卡")
        old.created = now.addingTimeInterval(-86400)
        var mid = RelayCard(source: business.id, target: developer.id, title: "中卡", brief: "中卡")
        mid.created = now.addingTimeInterval(-3600)
        var fresh = RelayCard(source: business.id, target: developer.id, title: "新卡", brief: "新卡")
        fresh.created = now
        var done = RelayCard(source: business.id, target: developer.id, title: "已发", brief: "已发", status: .sent)
        done.created = now.addingTimeInterval(-10)
        project.cards = [fresh, done, old, mid]
        try check(project.awaitingCards().map(\.title) == ["老卡", "中卡", "新卡"])
        try check(project.historyCards().map(\.title) == ["已发"])
    }

    func codexHistoryKeepsOnlyRecentMessages() throws {
        // Codex 历史只保留最近 100 条（和 Claude 一致），长会话不会把几百条全塞进界面。
        // 轮次按 API 的倒序（sortDirection=desc）传入，解析后按时间正序输出，保留最近 100 条。
        var turns: [CodexObject] = []
        for index in (1...60).reversed() {
            turns.append([
                "id": "turn-\(index)",
                "items": [
                    ["type": "userMessage", "id": "u\(index)", "content": "问\(index)"],
                    ["type": "agentMessage", "id": "a\(index)", "text": "答\(index)"],
                ],
            ])
        }
        let parsed = CodexAdapter.historyMessages(from: turns)
        try check(parsed.count == 100)
        try check(parsed.first?.text == "问11")
        try check(parsed.last?.text == "答60")
    }

    func claudeNativeIDsMatchByContent() throws {
        // Claude 原生 ID 按内容取：尾部最后一条不一定是本轮的，内容对得上的优先；
        // 对不上的时候再回退到最后一条。
        let userID = UUID(), replyID = UUID(), staleID = UUID()
        let candidates: [(uuid: UUID?, type: String, text: String?)] = [
            (userID, "user", "核对退款规则"),
            (replyID, "assistant", "已核对。"),
            (staleID, "assistant", "本轮摘要：已完成核对。"),
        ]
        let picked = ClaudeAdapter.pickTurnNativeIDs(
            candidates: candidates, userText: "核对退款规则", replyText: "已核对。")
        try check(picked.user == userID.uuidString)
        try check(picked.reply == replyID.uuidString)
        let fallback = ClaudeAdapter.pickTurnNativeIDs(
            candidates: candidates, userText: "另一件事", replyText: "另一条回复")
        try check(fallback.user == userID.uuidString)
        try check(fallback.reply == staleID.uuidString)
        try check(ClaudeAdapter.pickTurnNativeIDs(candidates: [], userText: "x", replyText: "y") == (nil, nil))
    }

    func decodeKeepsValidCardsAndReportsLoss() throws {
        // 交接解析不再全盘丢弃：一张卡无效只跳过那张，有效的照常出卡；块后还有文字也不丢卡。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let mixed = """
            已确认。
            <relay_tasks>
            [{"target":"not-a-uuid","title":"坏卡","brief":"坏卡","acceptance":""},
             {"target":"\(developer.id)","title":"好卡","brief":"好卡","acceptance":""}]
            </relay_tasks>
            另外请注意回归范围。
            """
        let (mixedText, mixedCards) = RelayProtocol.decode(mixed, from: business, in: project)
        try check(mixedCards.count == 1)
        try check(mixedCards.first?.title == "好卡")
        try check(mixedText.contains("另外请注意回归范围。"))
        // 块在但 JSON 读不懂：不悄悄丢卡，正文里告诉用户重新生成。
        let broken = "已确认。\n<relay_tasks>\n不是 JSON\n</relay_tasks>\n"
        let (brokenText, brokenCards) = RelayProtocol.decode(broken, from: business, in: project)
        try check(brokenCards.isEmpty)
        try check(brokenText.contains("交接解析失败"))
        // 每张卡都无效：同样告诉用户，而不是只剩一段没卡的回复。
        let allBad = """
            已确认。
            <relay_tasks>
            [{"target":"not-a-uuid","title":"坏卡","brief":"坏卡","acceptance":""}]
            </relay_tasks>
            """
        let (allBadText, allBadCards) = RelayProtocol.decode(allBad, from: business, in: project)
        try check(allBadCards.isEmpty)
        try check(allBadText.contains("交接解析失败"))
        // 超过 8 张只保留前 8 张，并告诉用户分批生成。
        let many = (1...9).map { #"{"target":"\#(developer.id)","title":"任务\#($0)","brief":"任务\#($0)","acceptance":""}"# }
            .joined(separator: ",\n")
        let (manyText, manyCards) = RelayProtocol.decode(
            "已确认。\n<relay_tasks>\n[\(many)]\n</relay_tasks>\n", from: business, in: project)
        try check(manyCards.count == 8)
        try check(manyText.contains("最多保留 8 张"))
    }

    func duplicateProposalsAreDeduped() throws {
        // AI 一次返回两张完全相同的卡时只留一张；内容不同的卡不受影响。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let reply = """
            已确认。
            <relay_tasks>
            [{"target":"\(developer.id)","title":"做一件事","brief":"做一件事","acceptance":""},
             {"target":"\(developer.id)","title":"做一件事","brief":"做一件事","acceptance":""},
             {"target":"\(developer.id)","title":"另一件事","brief":"另一件事","acceptance":""}]
            </relay_tasks>
            """
        let (text, cards) = RelayProtocol.decode(reply, from: business, in: project)
        try check(text == "已确认。")
        try check(cards.count == 2)
        try check(cards.map(\.title) == ["做一件事", "另一件事"])
        try check(cards.allSatisfy { $0.target == developer.id && $0.status == .pending })
    }

    func relativeTimeStrings() throws {
        // 卡片相对时间：刚刚、分钟、小时、天四档，刚好在边界上进下一档。
        let now = Date()
        try check(RelayTime.agoString(from: now.addingTimeInterval(-30), now: now) == "刚刚")
        try check(RelayTime.agoString(from: now.addingTimeInterval(-60), now: now) == "1分钟前")
        try check(RelayTime.agoString(from: now.addingTimeInterval(-90), now: now) == "1分钟前")
        try check(RelayTime.agoString(from: now.addingTimeInterval(-3600), now: now) == "1小时前")
        try check(RelayTime.agoString(from: now.addingTimeInterval(-7200), now: now) == "2小时前")
        try check(RelayTime.agoString(from: now.addingTimeInterval(-86400 * 3), now: now) == "3天前")
        try check(RelayTime.agoString(from: now.addingTimeInterval(60), now: now) == "刚刚")
    }

    func roleLastMessageAgoText() throws {
        // 侧边栏最后消息时间：没有消息时不显示；有消息时写最后一条是多久前。
        var role = RelayRole(kind: .developer)
        try check(RoleStatus.lastMessageAgo(for: role) == nil)
        let now = Date()
        role.messages.append(RelayMessage(isUser: false, text: "已核对。", created: now.addingTimeInterval(-120)))
        try check(RoleStatus.lastMessageAgo(for: role, now: now) == "最后消息 · 2分钟前")
    }

    func scrollStaysPutWhenScrolledUp() throws {
        // 内容底端在可视区域内或刚超出一点时可以自动滚到底；已上翻很远时不能自动滚。
        try check(ConversationScroll.isNearBottom(endMaxY: 700, viewportHeight: 700))
        try check(ConversationScroll.isNearBottom(endMaxY: 800, viewportHeight: 700))
        try check(!ConversationScroll.isNearBottom(endMaxY: 1200, viewportHeight: 700))
        try check(ConversationScroll.isNearBottom(endMaxY: 820, viewportHeight: 700, threshold: 120))
        try check(!ConversationScroll.isNearBottom(endMaxY: 821, viewportHeight: 700, threshold: 120))
    }

    func conversationSearchFindsMatches() throws {
        // 对话内搜索：按文本找，忽略大小写，空查询不返回；上下标越过边界回到另一头。
        let messages = [
            RelayMessage(isUser: true, text: "请实现登录表单"),
            RelayMessage(isUser: false, text: "登录表单已实现，支持键盘提交。"),
            RelayMessage(isUser: true, text: "再核对退款规则"),
            RelayMessage(isUser: false, text: "退款规则已核对。"),
        ]
        let found = ConversationSearch.matches(in: messages, query: "登录", text: \.text)
        try check(found.count == 2)
        try check(found[0].text == "请实现登录表单")
        try check(ConversationSearch.matches(in: messages, query: "LOGIN", text: \.text).isEmpty)
        try check(ConversationSearch.matches(in: messages, query: "  ", text: \.text).isEmpty)
        try check(ConversationSearch.nextIndex(current: 1, count: 2) == 0)
        try check(ConversationSearch.previousIndex(current: 0, count: 2) == 1)
        try check(ConversationSearch.nextIndex(current: 0, count: 0) == 0)
    }

    func conversationSearchOptionsMatchCaseAndWholeWord() throws {
        // 对话内搜索选项：默认不区分大小写、包含匹配；区分大小写时 "Card"
        // 不命中 "card"；全词匹配时 "卡" 不命中 "卡片"，"Cards" 也不命中。
        let messages = [
            RelayMessage(isUser: true, text: "Card"),
            RelayMessage(isUser: false, text: "Cards"),
            RelayMessage(isUser: true, text: "a Card."),
            RelayMessage(isUser: false, text: "card"),
            RelayMessage(isUser: true, text: "卡"),
            RelayMessage(isUser: false, text: "卡片"),
            RelayMessage(isUser: true, text: "卡。"),
        ]
        let sensitive = ConversationSearch.Options(caseSensitive: true)
        try check(ConversationSearch.matches(in: messages, query: "Card", text: \.text, options: sensitive).count == 3)
        try check(ConversationSearch.matches(in: messages, query: "card", text: \.text, options: sensitive).count == 1)
        let whole = ConversationSearch.Options(wholeWord: true)
        try check(ConversationSearch.matches(in: messages, query: "Card", text: \.text, options: whole)
            .map(\.text) == ["Card", "a Card.", "card"])
        try check(ConversationSearch.matches(in: messages, query: "卡", text: \.text, options: whole)
            .map(\.text) == ["卡", "卡。"])
        let both = ConversationSearch.Options(caseSensitive: true, wholeWord: true)
        try check(ConversationSearch.matches(in: messages, query: "Card", text: \.text, options: both)
            .map(\.text) == ["Card", "a Card."])
        try check(ConversationSearch.matches(in: messages, query: "card", text: \.text, options: both)
            .map(\.text) == ["card"])
        // 默认行为不变：不区分大小写、包含匹配。
        try check(ConversationSearch.matches(in: messages, query: "Card", text: \.text).count == 4)
        try check(ConversationSearch.matches(in: messages, query: "卡", text: \.text).count == 3)
    }

    func conversationSearchAttachmentsOnly() throws {
        // 对话内搜索只看有附件：同句话在没带附件的消息里也
        // 出现过时，只留带了附件的那几条，附件为空数组的不算；
        // 关着时和以前一样，和全词匹配叠加。
        let messages = [
            RelayMessage(isUser: true, text: "登录页截图",
                         attachments: [RelayAttachment(name: "登录页.png", isImage: true)]),
            RelayMessage(isUser: false, text: "登录页好了"),
            RelayMessage(isUser: true, text: "登录页空附件", attachments: []),
            RelayMessage(isUser: false, text: "登录页日志",
                         attachments: [RelayAttachment(name: "日志.txt", isImage: false)]),
        ]
        try check(ConversationSearch.matches(in: messages, query: "登录页", text: \.text).count == 4)
        let only = ConversationSearch.Options(attachmentsOnly: true)
        try check(ConversationSearch.matches(in: messages, query: "登录页", text: \.text,
                                             options: only)
            .map(\.text) == ["登录页截图", "登录页日志"])
        // 和全词叠加：带附件的两条里“登录页”都挨着汉字，全词不命中。
        let wholeOnly = ConversationSearch.Options(wholeWord: true, attachmentsOnly: true)
        try check(ConversationSearch.matches(in: messages, query: "登录页", text: \.text,
                                             options: wholeOnly).isEmpty)
        // 搜附件名也一样：只看有附件时按文件名找得到那条。
        let byName = ConversationSearch.matches(
            in: messages, query: "日志.txt",
            text: { ConversationSearch.searchableText(for: $0, displayText: \.text) },
            options: only)
        try check(byName.map(\.text) == ["登录页日志"])
    }

    func conversationSearchCancelledOnly() throws {
        // 对话内搜索只看已中止：一轮跑一半中止后只留了半截回复，
        // 复盘时只在中止过的消息里找，跑完的同句话不算；关着时
        // 和以前一样，和只看有附件叠加。
        let messages = [
            RelayMessage(isUser: true, text: "登录页改一下"),
            RelayMessage(isUser: false, text: "登录页改到一半", cancelled: true),
            RelayMessage(isUser: false, text: "登录页改完了"),
            RelayMessage(isUser: false, text: "登录页带截图中止",
                         attachments: [RelayAttachment(name: "登录页.png", isImage: true)],
                         cancelled: true),
        ]
        try check(ConversationSearch.matches(in: messages, query: "登录页", text: \.text).count == 4)
        let only = ConversationSearch.Options(cancelledOnly: true)
        try check(ConversationSearch.matches(in: messages, query: "登录页", text: \.text,
                                             options: only)
            .map(\.text) == ["登录页改到一半", "登录页带截图中止"])
        // 和只看有附件叠加：中止过的里带附件的只剩一条。
        let both = ConversationSearch.Options(attachmentsOnly: true, cancelledOnly: true)
        try check(ConversationSearch.matches(in: messages, query: "登录页", text: \.text,
                                             options: both)
            .map(\.text) == ["登录页带截图中止"])
    }

    func conversationSearchOptionsHasActiveOptionDetectsSwitches() throws {
        // 对话内搜索一键清除选项：四个选项全关时不给入口，任一
        // 开着就算有筛选，和待处理总览、全局搜索同一口径。
        try check(!ConversationSearch.Options().hasActiveOption)
        try check(ConversationSearch.Options(caseSensitive: true).hasActiveOption)
        try check(ConversationSearch.Options(wholeWord: true).hasActiveOption)
        try check(ConversationSearch.Options(attachmentsOnly: true).hasActiveOption)
        try check(ConversationSearch.Options(cancelledOnly: true).hasActiveOption)
        try check(ConversationSearch.Options(caseSensitive: true, wholeWord: true,
                                             attachmentsOnly: true,
                                             cancelledOnly: true).hasActiveOption)
    }

    func globalSearchOptionsMatchCaseAndWholeWord() throws {
        // 全局搜索选项：和对话内 ⌘F 同一口径，默认不区分大小写、包含匹配；
        // 区分大小写时 "Card" 不命中 "card"；全词匹配时 "卡" 不命中 "卡片"；
        // 四类结果（消息、卡片、附件、分支）都按同一口径算。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessage("Card", to: business.id, in: &project)
        addMessage("Cards", to: business.id, in: &project)
        addMessage("a Card.", to: business.id, in: &project)
        addMessage("card", to: business.id, in: &project)
        addMessage("卡", to: business.id, in: &project)
        addMessage("卡片", to: business.id, in: &project)
        addMessage("卡。", to: business.id, in: &project)
        let sensitive = GlobalSearch.Options(caseSensitive: true)
        try check(GlobalSearch.search(in: project, query: "Card", options: sensitive).count == 3)
        try check(GlobalSearch.search(in: project, query: "card", options: sensitive).count == 1)
        let whole = GlobalSearch.Options(wholeWord: true)
        try check(GlobalSearch.search(in: project, query: "Card", options: whole).map(\.message.text) == ["Card", "a Card.", "card"])
        try check(GlobalSearch.search(in: project, query: "卡", options: whole).map(\.message.text) == ["卡", "卡。"])
        let both = GlobalSearch.Options(caseSensitive: true, wholeWord: true)
        try check(GlobalSearch.search(in: project, query: "Card", options: both).map(\.message.text) == ["Card", "a Card."])
        // 默认行为不变：不区分大小写、包含匹配。
        try check(GlobalSearch.search(in: project, query: "Card").count == 4)
        try check(GlobalSearch.search(in: project, query: "卡").count == 3)
        // 卡片：标题和口令都搜，区分大小写时只命中同大小写的。
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "Card", brief: "大写标题"),
            RelayCard(source: business.id, target: developer.id, title: "小写", brief: "card 在口令里"),
        ]
        try check(GlobalSearch.searchCards(in: project, query: "Card", options: sensitive).map(\.card.title) == ["Card"])
        try check(GlobalSearch.searchCards(in: project, query: "card").count == 2)
        // 附件：文件名区分大小写。
        addMessageWithAttachment("图", name: "Card.png", to: business.id, in: &project)
        addMessageWithAttachment("图", name: "card.png", to: developer.id, in: &project)
        try check(GlobalSearch.searchAttachments(in: project, query: "Card", options: sensitive).map(\.attachment.name) == ["Card.png"])
        try check(GlobalSearch.searchAttachments(in: project, query: "card").count == 2)
        // 分支：备注里写 "Card"，区分大小写时小写 "card" 不命中。
        if var role = project.role(business.id) {
            role.note = "Card 备注"
            project.roles.replaceByID(role)
        }
        try check(GlobalSearch.searchRoles(in: project, query: "Card", options: sensitive).count == 1)
        try check(GlobalSearch.searchRoles(in: project, query: "card", options: sensitive).isEmpty)
    }

    func globalSearchHighlightAndSnippetRespectOptions() throws {
        // 高亮分段和摘要按搜索选项算：区分大小写时只加粗同大小写的，
        // 全词时只加粗独立成词的；摘要窗口也围着符合选项的命中截。
        let sensitive = GlobalSearch.Options(caseSensitive: true)
        let cased = GlobalSearch.highlightedSegments("Card card", query: "Card", options: sensitive)
        try check(cased.count == 2)
        try check(cased[0] == ("Card", true))
        try check(cased[1] == (" card", false))
        let whole = GlobalSearch.Options(wholeWord: true)
        let worded = GlobalSearch.highlightedSegments("卡片 卡", query: "卡", options: whole)
        try check(worded.count == 2)
        try check(worded[0] == ("卡片 ", false))
        try check(worded[1] == ("卡", true))
        // 默认行为不变：不区分大小写、包含匹配，两处都加粗。
        let plain = GlobalSearch.highlightedSegments("Card card", query: "Card")
        try check(plain.count == 3)
        try check(plain[0] == ("Card", true))
        try check(plain[2] == ("card", true))
        // 摘要：小写 "card" 在前、大写 "Card" 在 100 字后；默认围着第一处
        // 截，区分大小写时围着大写那处截，前面补省略号。
        let body = "card " + String(repeating: "x", count: 100) + " Card"
        let message = RelayMessage(isUser: true, text: body)
        try check(GlobalSearch.snippet(for: message, query: "Card").hasPrefix("card"))
        let focused = GlobalSearch.snippet(for: message, query: "Card", options: sensitive)
        try check(focused.hasPrefix("…"))
        try check(focused.contains("Card"))
    }

    func slashCommandsMatchAndExpand() throws {
        // 斜杠指令：行首或空白后的 / 才唤出，单词里的 / 不算；前缀匹配优先。
        let atStart = try require(SlashCommands.query(in: "/派", at: NSRange(location: 2, length: 0)))
        try check(atStart.query == "派")
        let afterSpace = try require(SlashCommands.query(in: "请 /派", at: NSRange(location: 4, length: 0)))
        try check(afterSpace.query == "派")
        try check(SlashCommands.query(in: "abc/派", at: NSRange(location: 5, length: 0)) == nil)
        try check(SlashCommands.query(in: "/派 单", at: NSRange(location: 4, length: 0)) == nil)
        try check(SlashCommands.matching("").count == 5)
        try check(SlashCommands.matching("派").map(\.id) == ["assign"])
        try check(SlashCommands.matching("复").map(\.id) == ["review"])
        let assign = try require(SlashCommands.all.first { $0.id == "assign" })
        try check(assign.template.contains("任务卡"))
    }

    func slashMatchingIncludesPromptTemplates() throws {
        // 斜杠建议带常用口令：内置指令排前面，模板按标题筛、跟在后面；
        // 选模板填的是正文；总数封顶，模板攒多了列表不无限长。
        let templates = [
            PromptTemplate(title: "查日志", body: "请看最近的错误日志并定位原因。"),
            PromptTemplate(title: "发版检查", body: "请按发版清单逐项核对。"),
        ]
        let all = SlashCommands.matching("", templates: templates)
        try check(all.count == 7)
        try check(all.prefix(5).map(\.id) == SlashCommands.all.map(\.id))
        try check(all.last?.name == "/发版检查")
        try check(all.last?.template == "请按发版清单逐项核对。")
        // 敲标题里的词只留对得上的模板，内置指令照常按名字筛。
        let byTitle = SlashCommands.matching("发版", templates: templates)
        try check(byTitle.map(\.name) == ["/发版检查"])
        // 敲“查”：内置的 /复查 名字里有，两个模板标题里也都有
        // （查日志、发版检查），内置排前面、模板按原顺序跟在后面。
        let mixed = SlashCommands.matching("查", templates: templates)
        try check(mixed.map(\.name) == ["/复查", "/查日志", "/发版检查"])
        try check(SlashCommands.matching("不存在的词", templates: templates).isEmpty)
        // 没传模板时和以前一样，只有内置指令。
        try check(SlashCommands.matching("").count == 5)
        // 模板很多时封顶 8 条，内置指令不被挤掉。
        let many = (1...10).map { PromptTemplate(title: "模板\($0)", body: "正文\($0)") }
        let capped = SlashCommands.matching("", templates: many)
        try check(capped.count == SlashCommands.maximumSuggestions)
        try check(capped.prefix(5).map(\.id) == SlashCommands.all.map(\.id))
    }

    func slashTemplateHintShowsBodyPreview() throws {
        // 斜杠建议模板行说明：写正文第一行非空行，选之前先看到要填
        // 什么；太长截断加省略号，正文是空的退回“常用口令”；
        // 内置指令的说明不变，模板按标题筛的口径也不变。
        let templates = [
            PromptTemplate(title: "查日志", body: "请看最近的错误日志并定位原因。\n第二行不显示"),
        ]
        try check(SlashCommands.matching("", templates: templates).last?.hint
                  == "请看最近的错误日志并定位原因。")
        try check(SlashCommands.templateHint(body: "\n\n  先跑回归再汇报  \n细节")
                  == "先跑回归再汇报")
        let long = SlashCommands.templateHint(body: String(repeating: "长", count: 40))
        try check(long.count == 29)
        try check(long.hasSuffix("…"))
        try check(SlashCommands.templateHint(body: "   \n  ") == "常用口令")
        try check(SlashCommands.matching("派").first?.hint == "让当前 AI 生成一张任务卡")
    }

    func cardFilterAppliesStatusTargetQuery() throws {
        // 卡片筛选：状态、接收分支、关键字三者叠加；关键字查标题、口令、来源或接收分支名。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "落地登录", brief: "实现登录表单"),
            RelayCard(source: business.id, target: developer.id, title: "修 Bug", brief: "回归", status: .sent),
            RelayCard(source: business.id, target: tester.id, title: "核对", brief: "登录流程"),
            RelayCard(source: business.id, target: developer.id, title: "失败的卡", brief: "超时", status: .failed),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        let pending = CardFilter.apply(cards: project.cards, status: .pending, target: nil, query: "", roleName: name)
        try check(pending.map(\.title) == ["落地登录", "核对"])
        let toDeveloper = CardFilter.apply(cards: project.cards, status: .all, target: developer.id, query: "", roleName: name)
        try check(toDeveloper.map(\.title) == ["落地登录", "修 Bug", "失败的卡"])
        let failed = CardFilter.apply(cards: project.cards, status: .failed, target: nil, query: "", roleName: name)
        try check(failed.map(\.title) == ["失败的卡"])
        let byKeyword = CardFilter.apply(cards: project.cards, status: .all, target: nil, query: "登录", roleName: name)
        try check(byKeyword.map(\.title) == ["落地登录", "核对"])
        let byRole = CardFilter.apply(cards: project.cards, status: .all, target: nil, query: "测试", roleName: name)
        try check(byRole.map(\.title) == ["核对"])
    }

    func cardFilterKeywordMatchesAcceptanceAndNote() throws {
        // 交接面板关键字也搜验收和备注：只记得验收里写了什么、
        // 或自己备注里留了什么话时，敲那个词就能找到那张卡，
        // 和待处理总览关键字、全局搜索搜卡片同一口径；标题口令
        // 分支名的老口径不变，不相关的卡不混进来。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "落地登录",
                      brief: "实现登录表单", acceptance: "- 键盘提交\n- 报错有提示"),
            RelayCard(source: business.id, target: tester.id, title: "核对支付",
                      brief: "回归支付流程", note: "等财务确认口径再审"),
            RelayCard(source: business.id, target: developer.id, title: "修样式",
                      brief: "按钮对齐", acceptance: "- 间距一致", note: "不急"),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        let byAcceptance = CardFilter.apply(cards: project.cards, status: .all, target: nil,
                                            query: "键盘提交", roleName: name)
        try check(byAcceptance.map(\.title) == ["落地登录"])
        let byNote = CardFilter.apply(cards: project.cards, status: .all, target: nil,
                                      query: "财务", roleName: name)
        try check(byNote.map(\.title) == ["核对支付"])
        // 和状态筛选叠加：搜验收词再限待确认，还是那张。
        let pendingByAcceptance = CardFilter.apply(cards: project.cards, status: .pending,
                                                   target: nil, query: "报错", roleName: name)
        try check(pendingByAcceptance.map(\.title) == ["落地登录"])
        // 老口径不变：标题、口令、分支名照样搜得到。
        try check(CardFilter.apply(cards: project.cards, status: .all, target: nil,
                                   query: "登录", roleName: name).map(\.title) == ["落地登录"])
        try check(CardFilter.apply(cards: project.cards, status: .all, target: nil,
                                   query: "测试", roleName: name).map(\.title) == ["核对支付"])
        try check(CardFilter.apply(cards: project.cards, status: .all, target: nil,
                                   query: "不存在的词", roleName: name).isEmpty)
    }

    func cardFilterAppliesTimeRange() throws {
        // 交接面板按时间范围筛：今天 / 最近 7 天 / 最近 30 天只留
        // 范围内建的卡，口径和全局搜索一致；全部时间原样全留；
        // 和状态、关键字叠加，visible 导出同一份也跟着筛。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let day: TimeInterval = 24 * 3600
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "今天的卡",
                      brief: "登录", created: now),
            RelayCard(source: business.id, target: developer.id, title: "三天前的卡",
                      brief: "登录", created: now.addingTimeInterval(-3 * day)),
            RelayCard(source: business.id, target: developer.id, title: "十天前的卡",
                      brief: "支付", status: .sent, created: now.addingTimeInterval(-10 * day)),
            RelayCard(source: business.id, target: developer.id, title: "四十天前的卡",
                      brief: "登录", created: now.addingTimeInterval(-40 * day)),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        func titles(range: GlobalSearch.TimeRange, status: CardFilterStatus = .all,
                    query: String = "") -> [String] {
            CardFilter.apply(cards: project.cards, status: status, target: nil,
                             query: query, range: range, roleName: name, now: now)
                .map(\.title)
        }
        try check(titles(range: .all) == ["今天的卡", "三天前的卡", "十天前的卡", "四十天前的卡"])
        try check(titles(range: .today) == ["今天的卡"])
        try check(titles(range: .last7Days) == ["今天的卡", "三天前的卡"])
        try check(titles(range: .last30Days) == ["今天的卡", "三天前的卡", "十天前的卡"])
        // 和状态、关键字叠加：最近 30 天里待确认又带“登录”的，
        // 只剩今天和三天前两张（十天前的是已送达、讲支付）。
        try check(titles(range: .last30Days, status: .pending, query: "登录")
                  == ["今天的卡", "三天前的卡"])
        // visible 同一份：排序跟着走，筛掉的不进导出。
        let visible = CardFilter.visible(cards: project.cards, status: .all, target: nil,
                                         query: "", range: .last7Days,
                                         sortOrder: .newestFirst, roleName: name, now: now)
        try check(visible.map(\.title) == ["今天的卡", "三天前的卡"])
    }

    func cardFilterAppliesNotedOnly() throws {
        // 交接面板只看有备注：备注里写着为什么先不确认、要等谁，
        // 只留留过话的卡，备注只有空白的不算；关着时原样全留，
        // 和状态、关键字叠加，visible 导出同一份也跟着筛。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "等回传的卡",
                      brief: "登录", note: "等开发回传再确认"),
            RelayCard(source: business.id, target: developer.id, title: "没备注的卡",
                      brief: "登录"),
            RelayCard(source: business.id, target: developer.id, title: "空白备注的卡",
                      brief: "支付", note: "   "),
            RelayCard(source: developer.id, target: business.id, title: "已送达带备注",
                      brief: "登录", status: .sent, note: "已催过一次"),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        func titles(notedOnly: Bool, status: CardFilterStatus = .all,
                    query: String = "") -> [String] {
            CardFilter.apply(cards: project.cards, status: status, target: nil,
                             query: query, notedOnly: notedOnly, roleName: name)
                .map(\.title)
        }
        try check(titles(notedOnly: false).count == 4)
        try check(titles(notedOnly: true) == ["等回传的卡", "已送达带备注"])
        // 和状态叠加：只看有备注又只看待确认，剩等回传那张。
        try check(titles(notedOnly: true, status: .pending) == ["等回传的卡"])
        // 和关键字叠加：搜“支付”又只看有备注，空白备注那张不算。
        try check(titles(notedOnly: true, query: "支付").isEmpty)
        // visible 同一份：筛掉的不进导出。
        let visible = CardFilter.visible(cards: project.cards, status: .all, target: nil,
                                         query: "", notedOnly: true,
                                         sortOrder: .oldestFirst, roleName: name)
        try check(visible.map(\.title) == ["等回传的卡", "已送达带备注"])
    }

    func cardFilterAppliesAttachmentsOnly() throws {
        // 交接面板只看有附件：口令跟着截图或文件一起派的卡只留
        // 带了附件的，附件为空数组的不算；关着时原样全留，和
        // 状态、只看有备注叠加，visible 导出同一份也跟着筛。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "带截图的卡",
                      brief: "登录",
                      attachments: [RelayAttachment(name: "登录页.png", isImage: true)]),
            RelayCard(source: business.id, target: developer.id, title: "没附件的卡",
                      brief: "登录"),
            RelayCard(source: business.id, target: developer.id, title: "空附件的卡",
                      brief: "支付", attachments: []),
            RelayCard(source: developer.id, target: business.id, title: "已送达带文件",
                      brief: "登录", status: .sent,
                      attachments: [RelayAttachment(name: "日志.txt", isImage: false)],
                      note: "看日志"),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        func titles(attachmentsOnly: Bool, status: CardFilterStatus = .all,
                    notedOnly: Bool = false) -> [String] {
            CardFilter.apply(cards: project.cards, status: status, target: nil,
                             query: "", notedOnly: notedOnly,
                             attachmentsOnly: attachmentsOnly, roleName: name)
                .map(\.title)
        }
        try check(titles(attachmentsOnly: false).count == 4)
        try check(titles(attachmentsOnly: true) == ["带截图的卡", "已送达带文件"])
        // 和状态叠加：只看有附件又只看待确认，剩带截图那张。
        try check(titles(attachmentsOnly: true, status: .pending) == ["带截图的卡"])
        // 和只看有备注叠加：两样都有的只剩已送达带文件。
        try check(titles(attachmentsOnly: true, notedOnly: true) == ["已送达带文件"])
        // visible 同一份：筛掉的不进导出。
        let visible = CardFilter.visible(cards: project.cards, status: .all, target: nil,
                                         query: "", attachmentsOnly: true,
                                         sortOrder: .oldestFirst, roleName: name)
        try check(visible.map(\.title) == ["带截图的卡", "已送达带文件"])
    }

    func cardFilterAppliesUncheckedAcceptanceOnly() throws {
        // 交接面板只看验收未完成：有验收条件且没全部勾上的卡
        // 才算，没写验收条件的卡不算、全部勾完的不算；关着时
        // 原样全留，和状态、关键字叠加，visible 导出同一份也
        // 跟着筛。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "勾了一半的卡",
                      brief: "登录", acceptance: "- 能登录\n- 能退出",
                      checkedAcceptance: [0]),
            RelayCard(source: business.id, target: developer.id, title: "没勾的卡",
                      brief: "支付", acceptance: "- 能支付"),
            RelayCard(source: business.id, target: developer.id, title: "全勾完的卡",
                      brief: "登录", acceptance: "- 能登录",
                      checkedAcceptance: [0]),
            RelayCard(source: business.id, target: developer.id, title: "没验收的卡",
                      brief: "登录"),
            RelayCard(source: developer.id, target: business.id, title: "已送达没勾完",
                      brief: "登录", acceptance: "- 结果对", status: .sent),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        func titles(uncheckedOnly: Bool, status: CardFilterStatus = .all,
                    query: String = "") -> [String] {
            CardFilter.apply(cards: project.cards, status: status, target: nil,
                             query: query, uncheckedAcceptanceOnly: uncheckedOnly,
                             roleName: name).map(\.title)
        }
        try check(titles(uncheckedOnly: false).count == 5)
        try check(titles(uncheckedOnly: true)
                  == ["勾了一半的卡", "没勾的卡", "已送达没勾完"])
        // 和状态叠加：只看验收未完成又只看待确认，已送达那张不算。
        try check(titles(uncheckedOnly: true, status: .pending)
                  == ["勾了一半的卡", "没勾的卡"])
        // 和关键字叠加：搜“支付”只剩没勾的那张。
        try check(titles(uncheckedOnly: true, query: "支付") == ["没勾的卡"])
        // 纯函数口径：没验收条件不算未完成，勾选下标超出清单
        // 范围不算勾完。
        try check(AcceptanceChecklist.hasUnchecked(acceptance: "", checked: []) == false)
        try check(AcceptanceChecklist.hasUnchecked(acceptance: "- 能登录",
                                                   checked: [5]) == true)
        // visible 同一份：筛掉的不进导出。
        let visible = CardFilter.visible(cards: project.cards, status: .all, target: nil,
                                         query: "", uncheckedAcceptanceOnly: true,
                                         sortOrder: .oldestFirst, roleName: name)
        try check(visible.map(\.title) == ["勾了一半的卡", "没勾的卡", "已送达没勾完"])
    }

    func cardFilterAppliesKind() throws {
        // 按类型筛：派单、回传、子需求合并分开看，和状态筛选叠加；
        // 不传类型时和以前一样，三类都留。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "派单卡", brief: "做登录"),
            RelayCard(source: developer.id, target: business.id, title: "回传卡", brief: "已做完",
                      kind: .result),
            RelayCard(source: business.id, target: developer.id, title: "子需求卡", brief: "合并需求",
                      kind: .requirements, status: .sent),
            RelayCard(source: developer.id, target: business.id, title: "旧回传", brief: "上次的",
                      kind: .result, status: .returned),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        let results = CardFilter.apply(cards: project.cards, status: .all, target: nil,
                                       kind: .result, query: "", roleName: name)
        try check(results.map(\.title) == ["回传卡", "旧回传"])
        let pendingResults = CardFilter.apply(cards: project.cards, status: .pending, target: nil,
                                              kind: .result, query: "", roleName: name)
        try check(pendingResults.map(\.title) == ["回传卡"])
        let tasks = CardFilter.apply(cards: project.cards, status: .all, target: nil,
                                     kind: .task, query: "", roleName: name)
        try check(tasks.map(\.title) == ["派单卡"])
        let all = CardFilter.apply(cards: project.cards, status: .all, target: nil,
                                   query: "", roleName: name)
        try check(all.count == 4)
    }

    func cardFilterVisibleComposesFilterAndSort() throws {
        // 面板现在列出来的卡：筛选和排序一次算完，导出当前筛选导的
        // 就是这一份；筛掉的不混进来，顺序和屏幕上一致。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "老派单", brief: "做登录",
                      created: now.addingTimeInterval(-7200)),
            RelayCard(source: developer.id, target: business.id, title: "新回传", brief: "已做完",
                      kind: .result, created: now.addingTimeInterval(-3600)),
            RelayCard(source: business.id, target: developer.id, title: "新派单", brief: "做支付",
                      created: now),
            RelayCard(source: business.id, target: developer.id, title: "已送达", brief: "等回传",
                      status: .sent, created: now.addingTimeInterval(-1800)),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        let pendingNewest = CardFilter.visible(cards: project.cards, status: .pending,
                                               target: nil, query: "",
                                               sortOrder: .newestFirst, roleName: name)
        try check(pendingNewest.map(\.title) == ["新派单", "新回传", "老派单"])
        let pendingOldest = CardFilter.visible(cards: project.cards, status: .pending,
                                               target: nil, query: "",
                                               sortOrder: .oldestFirst, roleName: name)
        try check(pendingOldest.map(\.title) == ["老派单", "新回传", "新派单"])
        let resultsOnly = CardFilter.visible(cards: project.cards, status: .all,
                                             target: nil, kind: .result, query: "",
                                             sortOrder: .oldestFirst, roleName: name)
        try check(resultsOnly.map(\.title) == ["新回传"])
        let byKeyword = CardFilter.visible(cards: project.cards, status: .all,
                                           target: nil, query: "支付",
                                           sortOrder: .oldestFirst, roleName: name)
        try check(byKeyword.map(\.title) == ["新派单"])
    }

    func conversationExportMarkdown() throws {
        // 导出 Markdown：项目名、分支名、模型打头，用户与 AI 按顺序排，附件列名字，思路附在回复后。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        let messages = [
            RelayMessage(isUser: true, text: "核对退款规则"),
            RelayMessage(isUser: false, text: "已核对。", attachments: [RelayAttachment(name: "截图.png", isImage: true)],
                         activity: ["思路：读了退款代码"]),
        ]
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: \.text)
        try check(markdown.hasPrefix("# 示例 — 主业务\n\n模型：Codex\n"))
        try check(markdown.contains("## 用户 · "))
        try check(markdown.contains("\n\n核对退款规则"))
        try check(markdown.contains("## 主业务 · "))
        try check(markdown.contains("\n\n已核对。"))
        try check(markdown.contains("- 附件：截图.png"))
        try check(markdown.contains("思路与工具调用：\n- 思路：读了退款代码"))
        try check(markdown.hasSuffix("\n") && !markdown.hasSuffix("\n\n"))
    }

    func conversationExportIncludesAnswerModel() throws {
        // 导出带回答模型：第二十四轮只在界面上标了模型，导出里还是只有分支
        // 当前用的模型；分支中途换过模型时，导出里也要写清这句是谁答的。
        // 用户消息和没记模型的旧回复不写模型。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        let messages = [
            RelayMessage(isUser: true, text: "核对退款规则"),
            RelayMessage(isUser: false, text: "已核对。", model: "gpt-5"),
            RelayMessage(isUser: false, text: "旧回复，没记模型。"),
        ]
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: \.text)
        try check(markdown.contains(" · 模型：gpt-5\n"))
        try check(!markdown.contains("## 用户 · 模型"))
        try check(markdown.components(separatedBy: "模型：gpt-5").count == 2)

        let text = ConversationExport.plainText(projectName: project.name, role: role,
                                                messages: messages, displayText: \.text)
        try check(text.contains(" · 模型：gpt-5："))

        let json = ConversationExport.json(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        struct Decoded: Decodable {
            struct Message: Decodable { var speaker: String; var model: String? }
            var messages: [Message]
        }
        let decoded = try JSONDecoder().decode(Decoded.self, from: json.data(using: .utf8)!)
        try check(decoded.messages.map(\.model) == [nil, "gpt-5", nil])

        let html = ConversationExport.html(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        try check(html.contains(" · 模型：gpt-5"))

        var projectWithMessages = project
        addMessage("核对退款规则", to: role.id, in: &projectWithMessages)
        addMessage("已核对。", to: role.id, in: &projectWithMessages, isUser: false, model: "gpt-5")
        let whole = ConversationExport.projectMarkdown(project: projectWithMessages)
        try check(whole.contains(" · 模型：gpt-5\n"))
    }

    func conversationExportMarksCancelledReply() throws {
        // 中止后留下的半截回复：导出里也要标“已中止”，不然归档、发给别人
        // 复盘时读的人会以为 AI 自己说完了；用户消息和正常回复不标。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        let messages = [
            RelayMessage(isUser: true, text: "核对退款规则"),
            RelayMessage(isUser: false, text: "已核对一半……", model: "gpt-5", cancelled: true),
            RelayMessage(isUser: false, text: "已核对。", model: "gpt-5"),
        ]
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: \.text)
        try check(markdown.contains(" · 已中止\n"))
        try check(markdown.components(separatedBy: "已中止").count == 2)
        let text = ConversationExport.plainText(projectName: project.name, role: role,
                                                messages: messages, displayText: \.text)
        try check(text.contains(" · 已中止："))
        let html = ConversationExport.html(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        try check(html.contains(" · 已中止"))
        let json = ConversationExport.json(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        struct Decoded: Decodable {
            struct Message: Decodable { var speaker: String; var cancelled: Bool }
            var messages: [Message]
        }
        let decoded = try JSONDecoder().decode(Decoded.self, from: json.data(using: .utf8)!)
        try check(decoded.messages.map(\.cancelled) == [false, true, false])

        var projectWithMessages = project
        addMessage("核对退款规则", to: role.id, in: &projectWithMessages)
        addMessage("已核对一半……", to: role.id, in: &projectWithMessages, isUser: false,
                   model: "gpt-5", cancelled: true)
        let whole = ConversationExport.projectMarkdown(project: projectWithMessages)
        try check(whole.contains(" · 已中止\n"))
    }

    func conversationExportIncludesQuotedText() throws {
        // 导出对话带引用原文：应用里消息上方有“引用原文”芯片，导出成
        // 文件后芯片没了，读的人不知道这句是在回哪句；Markdown、纯文本、
        // HTML、JSON、整个项目导出都要带上原文首行，原文不在导出里时不写。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        let quoted = RelayMessage(isUser: false, text: "先定接口\n第二行再说")
        let reply = RelayMessage(isUser: true, text: "收到", quoteID: quoted.id)
        let messages = [quoted, reply]
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: \.text)
        try check(markdown.contains("引用：先定接口\n"))
        // 引用行只取原文首行：原文自己的正文照样整段导出（所以整份
        // 文件里仍有“第二行再说”），引用行后面直接是回复正文。
        try check(!markdown.contains("引用：先定接口\n第二行再说"))
        try check(markdown.contains("引用：先定接口\n收到"))
        let text = ConversationExport.plainText(projectName: project.name, role: role,
                                                messages: messages, displayText: \.text)
        try check(text.contains("引用：先定接口\n"))
        let html = ConversationExport.html(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        try check(html.contains("引用：先定接口"))
        let json = ConversationExport.json(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        struct Decoded: Decodable {
            struct Message: Decodable { var quote: String? }
            var messages: [Message]
        }
        let decoded = try JSONDecoder().decode(Decoded.self, from: json.data(using: .utf8)!)
        try check(decoded.messages.map(\.quote) == [nil, "先定接口"])
        // 原文不在导出里（只导了引用那条）时不写引用行，不编造。
        let orphan = ConversationExport.markdown(projectName: project.name, role: role,
                                                 messages: [reply], displayText: \.text)
        try check(!orphan.contains("引用："))
        // 整个项目导出同款。
        var projectWithMessages = project
        if var business = projectWithMessages.business {
            business.messages = messages
            projectWithMessages.roles.replaceByID(business)
        }
        let whole = ConversationExport.projectMarkdown(project: projectWithMessages)
        try check(whole.contains("引用：先定接口\n"))
    }

    func conversationExportIncludesRoleNote() throws {
        // 导出对话带分支备注：分支备注是“一句话说明这个分支负责什么”，
        // 导出发给别人复盘时，备注跟着文件走，不用另写说明；没写备注时不写这行。
        let project = RelayProject(name: "示例", directory: "/tmp")
        var role = try require(project.business)
        role.note = "  只维护主 PRD，不写代码  "
        let messages = [RelayMessage(isUser: true, text: "核对退款规则")]
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: \.text)
        try check(markdown.contains("分支备注：只维护主 PRD，不写代码\n"))
        let text = ConversationExport.plainText(projectName: project.name, role: role,
                                                messages: messages, displayText: \.text)
        try check(text.contains("分支备注：只维护主 PRD，不写代码\n"))
        let html = ConversationExport.html(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        try check(html.contains("分支备注：只维护主 PRD，不写代码"))
        let json = ConversationExport.json(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        try check(json.contains("\"note\" : \"只维护主 PRD，不写代码\""))

        var plainRole = try require(project.business)
        plainRole.note = ""
        let plainMarkdown = ConversationExport.markdown(projectName: project.name, role: plainRole,
                                                        messages: messages, displayText: \.text)
        try check(!plainMarkdown.contains("分支备注"))
        try check(plainMarkdown.hasPrefix("# 示例 — 主业务\n\n模型：Codex\n"))

        var projectWithNote = RelayProject(name: "示例", directory: "/tmp")
        var business = try require(projectWithNote.business)
        business.note = "只维护主 PRD，不写代码"
        projectWithNote.roles.replaceByID(business)
        let whole = ConversationExport.projectMarkdown(project: projectWithNote)
        try check(whole.contains("## 主业务\n\n模型：Codex\n分支备注：只维护主 PRD，不写代码\n"))
    }

    func projectExportIncludesProjectNote() throws {
        // 导出整个项目带项目备注：第二十九轮给导出加了分支备注，项目备注
        // 还没跟上；发给别人复盘时项目是干嘛的不用另写说明，没写备注时不写这行。
        var project = RelayProject(name: "示例", directory: "/tmp")
        project.note = "  大众三期，CAN/LIN 协议工具  "
        let whole = ConversationExport.projectMarkdown(project: project)
        try check(whole.contains("项目备注：大众三期，CAN/LIN 协议工具\n"))
        var plainProject = RelayProject(name: "示例", directory: "/tmp")
        plainProject.note = ""
        try check(!ConversationExport.projectMarkdown(project: plainProject).contains("项目备注"))
    }

    func codeBlockFileSuggestedFilename() throws {
        // 代码块保存为文件：后缀按语言栏里的语言定，大小写和版本号不影响；
        // 不认识的语言和没写语言的都存成 .txt，不猜错后缀。
        try check(CodeBlockFile.suggestedFilename(language: "swift") == "代码.swift")
        try check(CodeBlockFile.suggestedFilename(language: "python") == "代码.py")
        try check(CodeBlockFile.suggestedFilename(language: "JavaScript") == "代码.js")
        try check(CodeBlockFile.suggestedFilename(language: "Swift 5.9") == "代码.swift")
        try check(CodeBlockFile.suggestedFilename(language: "c++") == "代码.cpp")
        try check(CodeBlockFile.suggestedFilename(language: "shell") == "代码.txt")
        try check(CodeBlockFile.suggestedFilename(language: nil) == "代码.txt")
        try check(CodeBlockFile.suggestedFilename(language: "") == "代码.txt")
    }

    func replyFilenameUsesFirstLine() throws {
        // 保存回复为文件：默认文件名取回复第一行纯文本（标题标记去掉），
        // 太长截断、非法字符换成 -，没有正文时叫“AI 回复”，带导出日期。
        let date = try require(Calendar.current.date(
            from: DateComponents(year: 2026, month: 12, day: 12, hour: 12)))
        try check(MessageCopy.replyFilename(reply: "# 登录方案\n\n正文", date: date)
            == "登录方案-20261212.md")
        try check(MessageCopy.replyFilename(reply: "路径 a/b: 先这样", date: date)
            == "路径 a-b- 先这样-20261212.md")
        try check(MessageCopy.replyFilename(reply: "这是一句很长很长很长很长很长的回复开头更多内容", date: date)
            == "这是一句很长很长很长很长很长的回复开头更-20261212.md")
        try check(MessageCopy.replyFilename(reply: "  \n", date: date) == "AI 回复-20261212.md")
    }

    func promptFilenameUsesFirstLine() throws {
        // 保存口令为文件：和保存回复同一条线，默认文件名取口令第一行
        // 纯文本，太长截断、非法字符换成 -，没有正文时叫“我的口令”。
        let date = try require(Calendar.current.date(
            from: DateComponents(year: 2026, month: 12, day: 12, hour: 12)))
        try check(MessageCopy.promptFilename(prompt: "请按 PRD 第一阶段派单\n\n附验收条件", date: date)
            == "请按 PRD 第一阶段派单-20261212.md")
        try check(MessageCopy.promptFilename(prompt: "路径 a/b: 先这样", date: date)
            == "路径 a-b- 先这样-20261212.md")
        try check(MessageCopy.promptFilename(prompt: "  \n", date: date) == "我的口令-20261212.md")
    }

    func exportStarredMessagesOnly() throws {
        // 只导出收藏的消息：星标的留下来，没星标的不进文件；一条收藏都没有时筛出来是空的。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        let messages = [
            RelayMessage(isUser: true, text: "核对退款规则"),
            RelayMessage(isUser: false, text: "已核对，结论写在这里。", starred: true),
            RelayMessage(isUser: false, text: "顺便提一句，不重要。"),
            RelayMessage(isUser: true, text: "这个结论很关键", starred: true),
        ]
        let starred = ConversationExport.starredMessages(in: messages)
        try check(starred.map(\.text) == ["已核对，结论写在这里。", "这个结论很关键"])
        try check(ConversationExport.starredMessages(in: Array(messages.prefix(1))).isEmpty)
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: starred, displayText: \.text)
        try check(markdown.contains("已核对，结论写在这里。"))
        try check(markdown.contains("这个结论很关键"))
        try check(!markdown.contains("核对退款规则"))
        try check(!markdown.contains("顺便提一句，不重要。"))
    }

    func mentionTargetSummaryListsRecipients() throws {
        // @ 提及接收方提示：@ 了谁就列谁，同一个提两次只列一次；没 @ 时不显示；
        // 已归档的分支 @ 了也不算，提它不会生成交接。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        try check(ConversationMentions.targetSummary(for: "@开发 帮我实现登录", in: project,
                                                    excluding: business.id) == "将请 AI 生成交接给：开发")
        try check(ConversationMentions.targetSummary(for: "@开发 @测试 一起看", in: project,
                                                    excluding: business.id) == "将请 AI 生成交接给：开发、测试")
        try check(ConversationMentions.targetSummary(for: "@开发 @开发 再说一遍", in: project,
                                                    excluding: business.id) == "将请 AI 生成交接给：开发")
        try check(ConversationMentions.targetSummary(for: "直接发，不提人", in: project,
                                                    excluding: business.id) == nil)
        var archivedDeveloper = try require(project.role(developer.id))
        archivedDeveloper.archived = true
        var archivedProject = project
        archivedProject.roles.replaceByID(archivedDeveloper)
        try check(ConversationMentions.targetSummary(for: "@开发 帮我实现登录", in: archivedProject,
                                                    excluding: business.id) == nil)
    }

    func quickSwitchFiltersAndSorts() throws {
        // ⌘K 快速切换：按名字、项目名或模型名过滤；空查询返回全部，归档的沉底。
        let projectID = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "示例", projectID: projectID, model: "gpt-5", pending: 2, archived: false),
            QuickSwitchItem(id: UUID(), name: "测试", project: "示例", projectID: projectID, model: "claude", pending: 0, archived: false),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "示例", projectID: projectID, model: "gpt-5", pending: 0, archived: true),
        ]
        let all = QuickSwitch.filter(items, query: "")
        try check(all.count == 3)
        try check(all.last?.name == "主业务")
        try check(QuickSwitch.filter(items, query: "claude").map(\.name) == ["测试"])
        try check(QuickSwitch.filter(items, query: "示例").count == 3)
        try check(QuickSwitch.filter(items, query: "不存在").isEmpty)
    }

    func quickSwitchKeepsRunningFlag() throws {
        // ⌘K 行显示执行中：running 跟着条目走过过滤和排序，不改原有顺序；
        // 归档的分支仍沉底，正在跑也不例外。
        let projectID = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "示例", projectID: projectID, model: "gpt-5", pending: 0, archived: false, running: true),
            QuickSwitchItem(id: UUID(), name: "测试", project: "示例", projectID: projectID, model: "claude", pending: 0, archived: false),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "示例", projectID: projectID, model: "gpt-5", pending: 0, archived: true, running: true),
        ]
        let all = QuickSwitch.filter(items, query: "")
        try check(all.map(\.name) == ["开发", "测试"].sorted {
            $0.localizedStandardCompare($1) == .orderedAscending
        } + ["主业务"])
        try check(all.first { $0.name == "开发" }?.running == true)
        try check(all.first { $0.name == "测试" }?.running == false)
        try check(all.last?.running == true)
    }

    func quickSwitchItemCarriesRoleNote() throws {
        // ⌘K 行显示分支备注：备注跟着条目走过过滤和排序，名字相似的分支
        // 靠备注分清；没写备注时为空串，不显示。
        let projectID = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "示例", projectID: projectID, model: "gpt-5", pending: 0, archived: false, note: "只写登录接口"),
            QuickSwitchItem(id: UUID(), name: "测试", project: "示例", projectID: projectID, model: "claude", pending: 0, archived: false),
        ]
        let all = QuickSwitch.filter(items, query: "")
        try check(all.first { $0.name == "开发" }?.note == "只写登录接口")
        try check(all.first { $0.name == "测试" }?.note == "")
        // 备注跟着条目走过过滤：按名字筛出来后备注还在。
        try check(QuickSwitch.filter(items, query: "开发").first?.note == "只写登录接口")
    }

    func quickSwitchItemCarriesUnreadCount() throws {
        // ⌘K 行显示未读消息数：未读数跟着条目走过过滤和排序，跳过去之前
        // 就知道这个分支有新消息没看；没写时默认 0，不显示。
        let projectID = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "示例", projectID: projectID, model: "gpt-5", pending: 0, archived: false, unread: 3),
            QuickSwitchItem(id: UUID(), name: "测试", project: "示例", projectID: projectID, model: "claude", pending: 0, archived: false),
        ]
        let all = QuickSwitch.filter(items, query: "")
        try check(all.first { $0.name == "开发" }?.unread == 3)
        try check(all.first { $0.name == "测试" }?.unread == 0)
        // 未读数跟着条目走过过滤：按名字筛出来后未读数还在。
        try check(QuickSwitch.filter(items, query: "开发").first?.unread == 3)
    }

    func quickSwitchItemCarriesDraftFlag() throws {
        // ⌘K 行显示草稿标记：草稿标记跟着条目走过过滤和排序，跳过去
        // 之前就知道哪个分支还留着半句话；没写时默认没有，不显示。
        let projectID = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "示例", projectID: projectID, model: "gpt-5", pending: 0, archived: false, draft: true),
            QuickSwitchItem(id: UUID(), name: "测试", project: "示例", projectID: projectID, model: "claude", pending: 0, archived: false),
        ]
        let all = QuickSwitch.filter(items, query: "")
        try check(all.first { $0.name == "开发" }?.draft == true)
        try check(all.first { $0.name == "测试" }?.draft == false)
        try check(QuickSwitch.filter(items, query: "开发").first?.draft == true)
    }

    func quickSwitchItemCarriesLastMessageAt() throws {
        // ⌘K 行显示最后一条消息时间：时间跟着条目走过过滤和排序，
        // 同名分支靠最近动过没有分清；没消息的分支为 nil，不显示。
        let projectID = UUID()
        let lastMessageAt = Date(timeIntervalSince1970: 1_700_000_000)
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "示例", projectID: projectID, model: "gpt-5", pending: 0, archived: false, lastMessageAt: lastMessageAt),
            QuickSwitchItem(id: UUID(), name: "测试", project: "示例", projectID: projectID, model: "claude", pending: 0, archived: false),
        ]
        let all = QuickSwitch.filter(items, query: "")
        try check(all.first { $0.name == "开发" }?.lastMessageAt == lastMessageAt)
        try check(all.first { $0.name == "测试" }?.lastMessageAt == nil)
        try check(QuickSwitch.filter(items, query: "开发").first?.lastMessageAt == lastMessageAt)
    }

    func quickSwitchGroupsByProject() throws {
        // ⌘K 按项目分组：多个项目时分支按项目分段，段按项目在数据里的顺序排，
        // 段内未归档在前、归档沉底，同组内按名字排；键盘导航走的顺序就是
        // 分段拼起来的顺序，和屏幕上看到的一致。
        let firstProject = UUID()
        let secondProject = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "测试", project: "二期", projectID: secondProject, model: "claude", pending: 0, archived: false),
            QuickSwitchItem(id: UUID(), name: "开发", project: "一期", projectID: firstProject, model: "gpt-5", pending: 0, archived: false),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "一期", projectID: firstProject, model: "gpt-5", pending: 0, archived: true),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "二期", projectID: secondProject, model: "gpt-5", pending: 0, archived: true),
        ]
        let all = QuickSwitch.filter(items, query: "")
        try check(all.map(\.project) == ["二期", "二期", "一期", "一期"])
        try check(all.map(\.name) == ["测试", "主业务", "开发", "主业务"])
        let groups = QuickSwitch.grouped(all)
        try check(groups.map(\.project) == ["二期", "一期"])
        try check(groups.map(\.items.count) == [2, 2])
        try check(groups.first?.items.map(\.name) == ["测试", "主业务"])
        // 同名项目靠 projectID 分段，不会并成一段。
        let twin = UUID()
        let twins = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "同名", projectID: firstProject, model: "gpt-5", pending: 0, archived: false),
            QuickSwitchItem(id: UUID(), name: "开发", project: "同名", projectID: twin, model: "gpt-5", pending: 0, archived: false),
        ]
        try check(QuickSwitch.grouped(twins).count == 2)
    }

    func roleOrderingPutsPinnedFirst() throws {
        // 分支置顶：置顶的排前面，组内保持原有顺序；都没置顶时顺序不变。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let roles = project.roles
        try check(RoleOrdering.sorted(roles).map(\.id) == roles.map(\.id))
        var pinned = roles
        pinned[1].pinned = true
        let sorted = RoleOrdering.sorted(pinned)
        try check(sorted.first?.id == roles[1].id)
        try check(sorted.dropFirst().map(\.id) == [roles[0].id, roles[2].id])
    }

    func roleOrderingMoveKeepsGroups() throws {
        // 拖拽排序：组内移到目标前面，置顶状态不变；拖到自己身上、
        // 拖的或目标不在列表里时原样返回。
        var roles = RelayProject(name: "示例", directory: "/tmp").roles
        roles[0].pinned = true
        roles[1].pinned = true
        let moved = RoleOrdering.moved(roles: roles, from: roles[2].id, before: roles[1].id)
        try check(moved.map(\.id) == [roles[0].id, roles[2].id, roles[1].id])
        try check(moved[1].pinned == false)
        try check(RoleOrdering.moved(roles: roles, from: roles[0].id, before: roles[0].id).map(\.id)
            == roles.map(\.id))
        try check(RoleOrdering.moved(roles: roles, from: UUID(), before: roles[0].id).map(\.id)
            == roles.map(\.id))
        try check(RoleOrdering.moved(roles: roles, from: roles[0].id, before: UUID()).map(\.id)
            == roles.map(\.id))
    }

    func moveRolePersistsOrder() throws {
        // 拖拽排序进磁盘：测试拖到开发前面后，数组顺序跟着变；
        // 开发置顶后，测试拖到主业务前面只改非置顶组内的顺序，
        // 主业务不会因为拖一下就置顶，开发仍排在最前面。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        store.moveRole(tester.id, before: developer.id)
        try check(store.project?.roles.map(\.id) == [business.id, tester.id, developer.id])
        store.togglePin(developer.id)
        store.moveRole(business.id, before: developer.id)
        let reordered = try require(store.project?.roles)
        try check(reordered.map(\.id) == [developer.id, business.id, tester.id])
        try check(reordered.first?.pinned == true)
        try check(reordered[1].pinned == false)
        try check(RoleOrdering.sorted(reordered).map(\.id) == [developer.id, business.id, tester.id])
    }

    func pinTogglePersists() throws {
        // 置顶切换进磁盘：置顶一次为 true，再点一次回 false。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let role = try require(store.project?.business)
        try check(!role.pinned)
        store.togglePin(role.id)
        try check(store.project?.role(role.id)?.pinned == true)
        store.togglePin(role.id)
        try check(store.project?.role(role.id)?.pinned == false)
    }

    func messageQuoteFormatsQuote() throws {
        // 引用回复：取前 3 行非空行、行首加 "> "，单行超长截断，空文本不引用。
        try check(MessageQuote.quote("第一行\n\n第二行\n第三行\n第四行") == "> 第一行\n> 第二行\n> 第三行")
        try check(MessageQuote.quote("  带空格  ") == "> 带空格")
        try check(MessageQuote.quote(String(repeating: "字", count: 130)).count == 123)
        try check(MessageQuote.quote("   \n  ") == "")
    }

    func messageQuoteStripLabelTakesFirstLine() throws {
        // 引用条摘要：只取第一个非空行、最多 40 字，超长截断；空文本不显示引用条。
        try check(MessageQuote.stripLabel("第一行\n第二行") == "第一行")
        try check(MessageQuote.stripLabel("\n  \n第二行") == "第二行")
        try check(MessageQuote.stripLabel(String(repeating: "字", count: 50)) == String(repeating: "字", count: 40) + "…")
        try check(MessageQuote.stripLabel("   \n  ") == "")
    }

    func roleNoteIsSavedWithRole() throws {
        // 分支备注：随分支设置保存，首尾空白去掉；没填备注的分支备注为空。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        var role = try require(store.project?.business)
        try check(role.note.isEmpty)
        role.note = "  只维护主 PRD，不写代码  "
        try check(store.saveRole(role))
        try check(store.project?.role(role.id)?.note == "只维护主 PRD，不写代码")
    }

    func unreadCountMarksReadOnSelect() async throws {
        // 未读角标：消息送到没在看的分支时计数（回传轮次的用户消息 + 回复共 2 条），
        // 点开分支后清零；正在看的分支新消息不算未读。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        let card = RelayCard(source: developer.id, target: business.id, title: "核对", brief: "核对一下")
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        store.confirmCard(saved.id)
        try await waitForTurns(store)
        try check(store.project?.role(business.id)?.unreadCount == 2)
        try check(store.project?.role(developer.id)?.unreadCount == 0)
        store.selectRole(business.id)
        try check(store.project?.role(business.id)?.unreadCount == 0)
    }

    func cardTimelineShowsCreatedAndStatus() throws {
        // 卡片时间线：待确认只有创建节点；已送达多一个状态节点，并算等待时长。
        let now = Date()
        let created = now.addingTimeInterval(-86400 * 2)
        let pending = RelayCard(source: UUID(), target: UUID(), title: "一", brief: "一", created: created)
        try check(CardTimeline.events(for: pending).count == 1)
        try check(CardTimeline.waitedLabel(for: pending, now: now) == "已等待 2 天")
        var sent = RelayCard(source: UUID(), target: UUID(), title: "二", brief: "二",
                             status: .sent, created: created)
        sent.updated = now.addingTimeInterval(-3600)
        let events = CardTimeline.events(for: sent)
        try check(events.count == 2)
        try check(events.last?.title == "已送达")
        try check(CardTimeline.waitedLabel(for: sent, now: now) == "创建到已送达共 1 天")
        // 旧数据没有状态变化时间：只显示创建节点，不编造第二个节点。
        var legacy = RelayCard(source: UUID(), target: UUID(), title: "三", brief: "三",
                               status: .sent, created: created)
        legacy.updated = nil
        try check(CardTimeline.events(for: legacy).count == 1)
    }

    func cardCancelStampsUpdated() throws {
        // 撤销卡片时打上状态变化时间：时间线第二个节点的日期有来源。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let card = RelayCard(source: business.id, target: developer.id, title: "核对", brief: "核对一下")
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        try check(saved.updated == nil)
        store.cancelCard(saved.id)
        let cancelled = try require(store.project?.cards.first)
        try check(cancelled.status == .cancelled)
        try check(cancelled.updated != nil)
        try check(cancelled.updated ?? .distantPast >= cancelled.created)
    }

    func quickActionCancelFailedCard() async throws {
        // 右键快捷撤销：派单轮次失败后卡片是 .failed，之前只能点开详情撤销；
        // 现在列表右键就能撤销，失败的卡不用再进详情。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in throw RelayError("模拟失败。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let card = RelayCard(source: business.id, target: developer.id, title: "核对", brief: "核对一下")
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        store.confirmCard(saved.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .failed)
        store.cancelCard(saved.id)
        try check(store.project?.cards.first?.status == .cancelled)
    }

    func cancelledCardCanBeRestored() async throws {
        // 已撤销的卡恢复为待确认：点错撤销时口令、验收、备注都还在记录里，
        // 恢复回来接着审，不用让 AI 重新生成一张；已经送出去的卡不能恢复，
        // 来源或接收分支被删掉的卡也不能恢复，免得恢复出一张发不出去的卡。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let card = RelayCard(source: business.id, target: developer.id, title: "核对", brief: "核对一下")
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        store.cancelCard(saved.id)
        try check(store.project?.cards.first?.status == .cancelled)
        store.restoreCard(saved.id)
        let restored = try require(store.project?.cards.first)
        try check(restored.status == .pending)
        try check(restored.title == "核对")
        try check(restored.brief == "核对一下")
        // 已经送出去的卡恢复不了：确认发送跑完一轮后状态是已送达，恢复不动。
        store.confirmCard(saved.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .sent)
        store.restoreCard(saved.id)
        try check(store.project?.cards.first?.status == .sent)
        // 接收分支被删掉的卡恢复不了：删分支时卡被一并撤销，恢复会指向不存在的分支。
        let second = RelayCard(source: business.id, target: developer.id, title: "再核对", brief: "再核对一下")
        store.saveCard(second)
        let secondSaved = try require(store.project?.cards.first { $0.title == "再核对" })
        store.cancelCard(secondSaved.id)
        store.deleteRole(developer.id)
        store.restoreCard(secondSaved.id)
        try check(store.project?.cards.first { $0.title == "再核对" }?.status == .cancelled)
    }

    func composerDraftsSurviveRestart() throws {
        // 草稿重启不丢：空草稿不存进字典，脏键和空值读回来时跳过，存取一轮后原文还在。
        let id = UUID()
        let saved = ComposerDrafts.saving([id: "写了一半的口令", UUID(): ""])
        try check(saved.count == 1)
        try check(saved[id.uuidString] == "写了一半的口令")
        let loaded = ComposerDrafts.loading(saved.merging(
            ["不是UUID": "脏数据", UUID().uuidString: ""]) { _, new in new })
        try check(loaded == [id: "写了一半的口令"])
    }

    func sentPromptHistoryPersistsPerRole() throws {
        // 已发口令历史：记的时候 trim、空的不记、超过 50 条丢最旧的；
        // 按分支存进 UserDefaults，切分支、重启后 ↑ 还能找回；
        // 存空历史把这一份删掉，别的分支不受影响。
        var history: [String] = []
        history = SentPromptHistory.appending("  做登录  ", to: history)
        history = SentPromptHistory.appending("   ", to: history)
        history = SentPromptHistory.appending("做支付", to: history)
        try check(history == ["做登录", "做支付"])
        var many: [String] = []
        for index in 1...55 { many = SentPromptHistory.appending("口令\(index)", to: many) }
        try check(many.count == SentPromptHistory.maximumCount)
        try check(many.first == "口令6")
        try check(many.last == "口令55")
        let roleA = UUID()
        let roleB = UUID()
        let saved = SentPromptHistory.saving([roleA: history, roleB: []])
        try check(saved.count == 1)
        let loaded = SentPromptHistory.loading(saved.merging(
            ["不是UUID": ["脏数据"], UUID().uuidString: []]) { _, new in new })
        try check(loaded == [roleA: history])
        let previous = UserDefaults.standard.object(forKey: SentPromptHistory.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: SentPromptHistory.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: SentPromptHistory.defaultsKey)
            }
        }
        SentPromptHistory.save(history, for: roleA)
        SentPromptHistory.save(["另一支的口令"], for: roleB)
        try check(SentPromptHistory.load(for: roleA) == history)
        try check(SentPromptHistory.load(for: roleB) == ["另一支的口令"])
        SentPromptHistory.save([], for: roleA)
        try check(SentPromptHistory.load(for: roleA).isEmpty)
        try check(SentPromptHistory.load(for: roleB) == ["另一支的口令"])
    }

    func messageStarTogglePersists() async throws {
        // 收藏消息：点一下星标进磁盘，重启应用还在，再点一下取消；不存在的消息 ID 不报错。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let role = try require(store.project?.business)
        store.send("核对一下")
        try await waitForTurns(store)
        let reply = try require(store.project?.role(role.id)?.messages.last)
        try check(!reply.starred)
        store.toggleStarred(messageID: reply.id, for: role.id)
        try check(store.project?.role(role.id)?.messages.last?.starred == true)
        store.toggleStarred(messageID: UUID(), for: role.id)
        try check(store.project?.role(role.id)?.messages.last?.starred == true)
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.project?.role(role.id)?.messages.last?.starred == true)
        reopened.toggleStarred(messageID: reply.id, for: role.id)
        try check(reopened.project?.role(role.id)?.messages.last?.starred == false)
    }

    func starredMessageDecodesFromOldData() throws {
        // 旧数据没有 starred 字段：按合成 Codable 的默认值解成 false，不会读坏历史。
        // 注意：真实旧数据一定有 id（存的时候就带了），缺的只是 starred，所以 JSON 里保留 id。
        let data = #"{"id":"6F2B1C3A-0000-4000-8000-000000000001","isUser":false,"text":"你好"}"#.data(using: .utf8)!
        let message = try JSONDecoder().decode(RelayMessage.self, from: data)
        try check(message.starred == false)
    }

    func oldRelayDataDecodesWithoutNewFields() throws {
        // 整份旧数据缺后加字段（pinned/note/readCount/starred/updated/checkedAcceptance）仍能解开，
        // 各按默认值补：这是升级不丢数据的底线，之前合成 Codable 会整份抛错。
        let data = """
        {"projects":[{"id":"6F2B1C3A-0000-4000-8000-000000000001","name":"示例","directory":"/tmp",
        "roles":[{"id":"6F2B1C3A-0000-4000-8000-000000000002","kind":"business","name":"主业务",
        "instructions":"做主业务","messages":[{"id":"6F2B1C3A-0000-4000-8000-000000000003",
        "isUser":false,"text":"你好"}]}],"cards":[{"id":"6F2B1C3A-0000-4000-8000-000000000004",
        "source":"6F2B1C3A-0000-4000-8000-000000000002","target":"6F2B1C3A-0000-4000-8000-000000000002",
        "title":"卡","brief":"做","acceptance":"- 一\\n- 二"}]}]}
        """.data(using: .utf8)!
        let restored = try JSONDecoder().decode(RelayData.self, from: data)
        let role = try require(restored.projects.first?.roles.first)
        try check(restored.projects.first?.note.isEmpty == true)
        try check(restored.projects.first?.lastRole == nil)
        try check(role.pinned == false)
        try check(role.note.isEmpty)
        try check(role.readCount == nil)
        try check(role.turnStats == nil)
        try check(role.messages.first?.starred == false)
        try check(role.messages.first?.cancelled == false)
        try check(role.messages.first?.quoteID == nil)
        try check(restored.promptTemplates.isEmpty)
        try check(restored.projects.first?.cards.first?.checkedAcceptance == [])
    }

    func relayMessageQuoteIDDecodesWithDefaultNil() throws {
        // 引用原文 id：旧数据没有该字段时解为 nil、不显示引用原文；有就读出来；
        // memberwise 初始化不写时默认也是 nil。
        let old = "{\"isUser\":true,\"text\":\"跟进一下\"}".data(using: .utf8)!
        try check(JSONDecoder().decode(RelayMessage.self, from: old).quoteID == nil)
        let quotedID = UUID()
        let data = "{\"isUser\":true,\"text\":\"跟进一下\",\"quoteID\":\"\(quotedID.uuidString)\"}".data(using: .utf8)!
        try check(JSONDecoder().decode(RelayMessage.self, from: data).quoteID == quotedID)
        try check(RelayMessage(isUser: true, text: "跟进一下").quoteID == nil)
    }

    func promptTemplatesSaveDeleteAndInsert() throws {
        // 口令模板：标题和正文都有的才存，空的拒绝；删掉的模板不再出现；
        // 插入时前后不是空白就补一个空格，插完光标停在正文末尾。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.saveTemplate(PromptTemplate(title: "  复查  ", body: "  按验收条件复查  "))
        try check(store.data.promptTemplates.count == 1)
        try check(store.data.promptTemplates.first?.title == "复查")
        store.saveTemplate(PromptTemplate(title: "", body: "空标题"))
        try check(store.data.promptTemplates.count == 1)
        try check(store.errorMessage != nil)
        store.errorMessage = nil
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.data.promptTemplates.count == 1)
        store.deleteTemplate(store.data.promptTemplates[0].id)
        try check(store.data.promptTemplates.isEmpty)
        store.deleteTemplate(UUID())
        try check(store.data.promptTemplates.isEmpty)

        let inserted = PromptTemplates.insert("请复查", into: "先说", at: NSRange(location: 2, length: 0))
        try check(inserted.text == "先说 请复查")
        try check(inserted.cursor.location == "先说 请复查".utf16.count)
        let appended = PromptTemplates.insert("请复查", into: "", at: nil)
        try check(appended.text == "请复查")
        let middle = PromptTemplates.insert("请复查", into: "前面 后面", at: NSRange(location: 2, length: 0))
        try check(middle.text == "前面 请复查 后面")
    }

    func promptTemplateSavedFromSentMessage() throws {
        // 已发口令存为常用口令：开头的引用块剥掉再存，标题先用正文
        // 首行（太长截断），同一句已经存过就不再给存，免得攒重复模板。
        try check(PromptTemplates.bodyForSaving(from: "按验收条件复查") == "按验收条件复查")
        try check(PromptTemplates.bodyForSaving(
            from: "> 上一句回复\n> 第二行\n\n按验收条件复查") == "按验收条件复查")
        try check(PromptTemplates.bodyForSaving(from: "> 只有引用块").isEmpty)
        try check(PromptTemplates.suggestedTitle(from: "按验收条件复查\n第二行") == "按验收条件复查")
        try check(PromptTemplates.suggestedTitle(
            from: "把这一阶段的改动按验收条件逐项复查一遍再汇报") == "把这一阶段的改动按验收条件逐项复查一遍再…")
        try check(PromptTemplates.suggestedTitle(from: "  ") == "常用口令")
        let saved = [PromptTemplate(title: "复查", body: "按验收条件复查")]
        try check(PromptTemplates.alreadySaved(body: " 按验收条件复查 ", in: saved) == true)
        try check(PromptTemplates.alreadySaved(body: "另一句", in: saved) == false)
    }

    func promptTemplateDuplicateInsertsCopyAfterOriginal() throws {
        // 复制模板：副本插在原模板后面，标题加“副本”、重名再加数字，
        // 正文原样，id 是新的；原模板不在列表里时副本加到最后。
        let first = PromptTemplate(title: "复查", body: "按验收条件复查")
        let second = PromptTemplate(title: "派单", body: "开始下一阶段")
        let copied = PromptTemplates.duplicated(first, in: [first, second])
        try check(copied.map(\.title) == ["复查", "复查 副本", "派单"])
        try check(copied[1].body == "按验收条件复查")
        try check(copied[1].id != first.id)
        let again = PromptTemplates.duplicated(first, in: copied)
        try check(again.map(\.title) == ["复查", "复查 副本 2", "复查 副本", "派单"])
        let orphan = PromptTemplates.duplicated(second, in: [first])
        try check(orphan.map(\.title) == ["复查", "派单 副本"])
    }

    func promptTemplatesMovedReorders() throws {
        // 模板排序：上移/下移一位，顺序就是斜杠建议和模板菜单的
        // 列法；挪出范围、模板不在列表里、offset 为 0 时原样返回；
        // 连挪两次能把最后一条挪到最前面，id 和正文不变。
        let first = PromptTemplate(title: "复查", body: "按验收条件复查")
        let second = PromptTemplate(title: "派单", body: "开始下一阶段")
        let third = PromptTemplate(title: "总结", body: "总结进展")
        let templates = [first, second, third]
        try check(PromptTemplates.moved(templates, id: third.id, offset: -1)
                    .map(\.title) == ["复查", "总结", "派单"])
        try check(PromptTemplates.moved(templates, id: first.id, offset: 1)
                    .map(\.title) == ["派单", "复查", "总结"])
        try check(PromptTemplates.moved(templates, id: first.id, offset: -1)
                    .map(\.title) == ["复查", "派单", "总结"])
        try check(PromptTemplates.moved(templates, id: third.id, offset: 1)
                    .map(\.title) == ["复查", "派单", "总结"])
        try check(PromptTemplates.moved(templates, id: UUID(), offset: -1)
                    .map(\.title) == ["复查", "派单", "总结"])
        try check(PromptTemplates.moved(templates, id: second.id, offset: 0)
                    .map(\.title) == ["复查", "派单", "总结"])
        let toFront = PromptTemplates.moved(
            PromptTemplates.moved(templates, id: third.id, offset: -1),
            id: third.id, offset: -1)
        try check(toFront.map(\.title) == ["总结", "复查", "派单"])
        try check(toFront.first?.id == third.id)
        try check(toFront.first?.body == "总结进展")
    }

    func promptTemplatesExportImportMerges() throws {
        // 模板导出再导入：只导标题正文都有效的、首尾空白裁掉；
        // 导入追加在现有后面、正文重复（和已有或同批）的跳过、
        // 空行跳过、每条新 id；文件读不懂返回 nil 不动现有。
        let existing = [PromptTemplate(title: "复查", body: "按验收条件复查")]
        let exported = try PromptTemplates.exportedData([
            PromptTemplate(title: " 派单 ", body: " 开始下一阶段 "),
            PromptTemplate(title: "", body: "没标题不导"),
            PromptTemplate(title: "复查副本", body: "按验收条件复查"),
            PromptTemplate(title: "总结", body: "总结进展"),
            PromptTemplate(title: "总结二", body: "总结进展"),
        ])
        let merged = try require(PromptTemplates.imported(from: exported, into: existing))
        try check(merged.map(\.title) == ["复查", "派单", "总结"])
        try check(merged.map(\.body) == ["按验收条件复查", "开始下一阶段", "总结进展"])
        try check(merged.first?.id == existing.first?.id)
        try check(Set(merged.map(\.id)).count == merged.count)
        // 同一份文件再导一次：正文都已经有了，一条不加。
        let again = try require(PromptTemplates.imported(from: exported, into: merged))
        try check(again.map(\.title) == ["复查", "派单", "总结"])
        // 手写的 JSON 也能导：空标题、空正文的行跳过。
        let handwritten = Data("""
            [{"title":"交接","body":"把结果交接回去"},
             {"title":"","body":"没标题"},
             {"title":"空正文","body":"  "}]
            """.utf8)
        let withHandwritten = try require(
            PromptTemplates.imported(from: handwritten, into: merged))
        try check(withHandwritten.map(\.title) == ["复查", "派单", "总结", "交接"])
        try check(PromptTemplates.imported(from: Data("不是 JSON".utf8), into: merged) == nil)
        try check(PromptTemplates.imported(from: Data("{}".utf8), into: merged) == nil)
        // 没有有效模板时导出来是空数组，导入后原样。
        let empty = try PromptTemplates.exportedData(
            [PromptTemplate(title: "", body: "")])
        try check(PromptTemplates.imported(from: empty, into: existing)?.count == 1)
    }

    func acceptanceChecklistParsesAndToggles() throws {
        // 验收清单：按行拆，"- "、"1. "、"• " 标记都去掉，空行跳过；勾选切换只改那一项。
        let items = AcceptanceChecklist.items(from: "- 支持键盘提交\n1. 回归通过\n• 报错有提示\n\n普通行", checked: [1])
        try check(items.map(\.text) == ["支持键盘提交", "回归通过", "报错有提示", "普通行"])
        try check(items.map(\.checked) == [false, true, false, false])
        try check(AcceptanceChecklist.items(from: "  ", checked: []).isEmpty)
        let toggled = AcceptanceChecklist.toggled([0, 2], index: 1)
        try check(toggled == [0, 1, 2])
        try check(AcceptanceChecklist.toggled(toggled, index: 0) == [1, 2])
    }

    func acceptanceChecklistProgressIsRatio() throws {
        // 验收进度：已勾选占全部的比例；全空、空清单时都为 0，不会除零。
        let none = AcceptanceChecklist.items(from: "- 一\n- 二", checked: [])
        try check(AcceptanceChecklist.progress(items: none) == 0)
        let half = AcceptanceChecklist.items(from: "- 一\n- 二", checked: [0])
        try check(AcceptanceChecklist.progress(items: half) == 0.5)
        let all = AcceptanceChecklist.items(from: "- 一\n- 二", checked: [0, 1])
        try check(AcceptanceChecklist.progress(items: all) == 1)
        try check(AcceptanceChecklist.progress(items: []) == 0)
    }

    func acceptanceChecklistUncheckedTextListsOnlyUnchecked() throws {
        // 复制未完成验收项：只列没勾的，每行“- ”开头；全勾上或空清单时为空。
        let items = AcceptanceChecklist.items(from: "- 一\n- 二\n- 三", checked: [1])
        try check(AcceptanceChecklist.uncheckedText(items: items) == "- 一\n- 三")
        let all = AcceptanceChecklist.items(from: "- 一\n- 二", checked: [0, 1])
        try check(AcceptanceChecklist.uncheckedText(items: all).isEmpty)
        try check(AcceptanceChecklist.uncheckedText(items: []).isEmpty)
    }

    func acceptanceChecklistAllTextKeepsCheckedState() throws {
        // 复制全部验收项：勾没勾都带上，每行“- [x]”或“- [ ]”开头；
        // 空清单时为空。
        let items = AcceptanceChecklist.items(from: "- 一\n- 二\n- 三", checked: [1])
        try check(AcceptanceChecklist.allText(items: items) == "- [ ] 一\n- [x] 二\n- [ ] 三")
        try check(AcceptanceChecklist.allText(items: []).isEmpty)
    }

    func acceptanceChecklistLineKeepsCheckedState() throws {
        // 复制单条验收项：和复制全部同一口径，勾没勾都带上；
        // 整份文本就是单行拼起来的，两处不会对不上。
        let items = AcceptanceChecklist.items(from: "- 一\n- 二", checked: [1])
        try check(AcceptanceChecklist.line(item: items[0]) == "- [ ] 一")
        try check(AcceptanceChecklist.line(item: items[1]) == "- [x] 二")
        try check(AcceptanceChecklist.allText(items: items)
            == items.map { AcceptanceChecklist.line(item: $0) }.joined(separator: "\n"))
    }

    func acceptanceChecklistTextCopiesWholeCard() throws {
        // 卡片行复制验收条件：直接从卡上的验收原文和勾选下标算，
        // 和卡片详情复制全部同一口径；没写验收时为空。
        try check(AcceptanceChecklist.text(acceptance: "- 一\n- 二\n- 三", checked: [0, 2])
            == "- [x] 一\n- [ ] 二\n- [x] 三")
        try check(AcceptanceChecklist.text(acceptance: "1. 一\n2. 二", checked: [])
            == "- [ ] 一\n- [ ] 二")
        try check(AcceptanceChecklist.text(acceptance: "  ", checked: [0]).isEmpty)
    }

    func acceptanceChecklistTogglePersists() throws {
        // 验收清单勾选进磁盘：点一下勾上，再点一下取消，越界下标忽略，重启后还在。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let card = RelayCard(source: business.id, target: developer.id, title: "核对",
                             brief: "核对一下", acceptance: "- 支持键盘提交\n- 回归通过")
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        store.toggleAcceptanceItem(cardID: saved.id, index: 0)
        try check(store.project?.cards.first?.checkedAcceptance == [0])
        store.toggleAcceptanceItem(cardID: saved.id, index: 0)
        try check(store.project?.cards.first?.checkedAcceptance == [])
        store.toggleAcceptanceItem(cardID: saved.id, index: 5)
        try check(store.project?.cards.first?.checkedAcceptance == [])
        store.toggleAcceptanceItem(cardID: saved.id, index: 1)
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.project?.cards.first?.checkedAcceptance == [1])
    }

    func acceptanceChecklistToggleAllSelectsAndClears() throws {
        // 验收清单全选 / 全不选：还没全勾上时返回全部下标，全勾上了返回空；
        // 空清单时全不选，旧的越界下标不算数；store 上走同一条路进磁盘。
        try check(AcceptanceChecklist.toggledAll([], count: 3) == [0, 1, 2])
        try check(AcceptanceChecklist.toggledAll([0], count: 3) == [0, 1, 2])
        try check(AcceptanceChecklist.toggledAll([0, 1, 2], count: 3) == [])
        try check(AcceptanceChecklist.toggledAll([0, 1, 2, 9], count: 3) == [])
        try check(AcceptanceChecklist.toggledAll([], count: 0) == [])
        try check(AcceptanceChecklist.allChecked([0, 1, 2, 9], count: 3) == true)
        try check(AcceptanceChecklist.allChecked([0, 1], count: 3) == false)
        try check(AcceptanceChecklist.allChecked([], count: 0) == false)
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let card = RelayCard(source: business.id, target: developer.id, title: "核对",
                             brief: "核对一下", acceptance: "- 支持键盘提交\n- 回归通过")
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        store.setAllAcceptanceItems(cardID: saved.id, checked: true)
        try check(store.project?.cards.first?.checkedAcceptance == [0, 1])
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.project?.cards.first?.checkedAcceptance == [0, 1])
        reopened.setAllAcceptanceItems(cardID: saved.id, checked: false)
        try check(reopened.project?.cards.first?.checkedAcceptance == [])
    }

    func recentRolesRecordAndLoad() throws {
        // ⌘K 最近分支：刚用的排最前面，重复只留一份，最多 5 个，脏键跳过，
        // 不在的分支不显示。
        let first = UUID()
        let second = UUID()
        let recorded = RecentRoles.record([first, second], id: second)
        try check(recorded == [second, first])
        let capped = [UUID(), UUID(), UUID(), UUID(), UUID(), UUID()]
            .reduce([] as [UUID]) { RecentRoles.record($0, id: $1) }
        try check(capped.count == 5)
        let loaded = RecentRoles.loading(["不是UUID", first.uuidString, second.uuidString])
        try check(loaded == [first, second])
        let items = [
            QuickSwitchItem(id: first, name: "主业务", project: "示例", projectID: UUID(),
                            model: "Codex", pending: 0, archived: false),
            QuickSwitchItem(id: second, name: "开发", project: "示例", projectID: UUID(),
                            model: "Codex", pending: 1, archived: false),
        ]
        try check(RecentRoles.recentItems(items, ids: [second, first, UUID()]).map(\.id) == [second, first])
    }

    func recentRolesRemoveSingleEntry() throws {
        // ⌘K 最近分支单条移除：只拿掉这一条，其余顺序不变；不在列表里
        // 时原样返回；全拿掉后是空列表。
        let first = UUID()
        let second = UUID()
        let third = UUID()
        try check(RecentRoles.removing([first, second, third], id: second) == [first, third])
        try check(RecentRoles.removing([first, second], id: third) == [first, second])
        try check(RecentRoles.removing([first], id: first).isEmpty)
        try check(RecentRoles.removing([], id: first).isEmpty)
    }

    func messageDaysGroupsByDayAndLabels() throws {
        // 消息按天分组：同一天进同一组，跨天另起一组；今天、昨天写中文，
        // 同年写月日，跨年写完整年份。
        let calendar = Calendar.current
        let now = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        let yesterday = try require(calendar.date(byAdding: .day, value: -1, to: now))
        let lastMonth = try require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 9, minute: 5)))
        let lastYear = try require(calendar.date(from: DateComponents(year: 2025, month: 12, day: 25, hour: 9, minute: 5)))
        let messages = [
            RelayMessage(isUser: true, text: "去年", created: lastYear),
            RelayMessage(isUser: false, text: "上月", created: lastMonth),
            RelayMessage(isUser: true, text: "昨天一", created: yesterday),
            RelayMessage(isUser: false, text: "昨天二", created: yesterday.addingTimeInterval(60)),
            RelayMessage(isUser: true, text: "今天", created: now),
        ]
        let groups = MessageDays.groups(for: messages, now: now)
        try check(groups.count == 4)
        try check(groups.map(\.label) == ["2025年12月25日", "11月30日", "昨天", "今天"])
        try check(groups[2].messages.count == 2)
        try check(MessageDays.label(for: now, now: now) == "今天")
        try check(MessageDays.groups(for: []).isEmpty)
    }

    func messageDaysFullLabelAlwaysWritesYear() throws {
        // 分隔线右键复制的完整日期：今天、昨天、同年都写全年月日，
        // 贴进汇报不用换算；和分隔线文案的今天/昨天口径分开。
        let calendar = Calendar.current
        let today = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        let yesterday = try require(calendar.date(byAdding: .day, value: -1, to: today))
        let lastYear = try require(calendar.date(from: DateComponents(year: 2025, month: 1, day: 2, hour: 9, minute: 5)))
        try check(MessageDays.fullLabel(for: today) == "2026年12月11日")
        try check(MessageDays.fullLabel(for: yesterday) == "2026年12月10日")
        try check(MessageDays.fullLabel(for: lastYear) == "2025年1月2日")
    }

    func messageJumpNextStarredCycles() throws {
        // 下一条收藏：还没跳过从第一条算起，之后一条一条往后，
        // 最后一条之后绕回第一条；上次那条不在这个对话里也从
        // 第一条算起；一条收藏都没有时没有落点。快捷键已登记。
        let messages = [
            RelayMessage(isUser: true, text: "口令一"),
            RelayMessage(isUser: false, text: "好回复一", starred: true),
            RelayMessage(isUser: true, text: "口令二"),
            RelayMessage(isUser: false, text: "好回复二", starred: true),
        ]
        try check(MessageJump.next(in: messages, after: nil, where: \.starred) == messages[1].id)
        try check(MessageJump.next(in: messages, after: messages[1].id, where: \.starred) == messages[3].id)
        try check(MessageJump.next(in: messages, after: messages[3].id, where: \.starred) == messages[1].id)
        try check(MessageJump.next(in: messages, after: UUID(), where: \.starred) == messages[1].id)
        try check(MessageJump.next(in: [messages[0]], after: nil, where: \.starred) == nil)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-starred" && $0.keys == "⌘⇧J" })
    }

    func messageJumpPreviousStarredCycles() throws {
        // 上一条收藏：还没跳过从最后一条算起，之后一条一条往前，
        // 第一条之前绕回最后一条；上次那条不在这个对话里也从
        // 最后一条算起；一条收藏都没有时没有落点。快捷键已登记。
        let messages = [
            RelayMessage(isUser: true, text: "口令一"),
            RelayMessage(isUser: false, text: "好回复一", starred: true),
            RelayMessage(isUser: true, text: "口令二"),
            RelayMessage(isUser: false, text: "好回复二", starred: true),
        ]
        try check(MessageJump.previous(in: messages, before: nil, where: \.starred) == messages[3].id)
        try check(MessageJump.previous(in: messages, before: messages[3].id, where: \.starred) == messages[1].id)
        try check(MessageJump.previous(in: messages, before: messages[1].id, where: \.starred) == messages[3].id)
        try check(MessageJump.previous(in: messages, before: UUID(), where: \.starred) == messages[3].id)
        try check(MessageJump.previous(in: [messages[0]], before: nil, where: \.starred) == nil)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-starred" && $0.keys == "⌘⌥⇧J" })
    }

    func messageJumpNextOwnSkipsHandoff() throws {
        // 下一条自己发的口令：只认自己发的普通消息，交接消息和
        // AI 回复都跳过；最后一条之后绕回第一条。快捷键已登记。
        let messages = [
            RelayMessage(isUser: true, text: "口令一"),
            RelayMessage(isUser: false, text: "回复一"),
            RelayMessage(isUser: true, text: "交接", handoffCardIDs: [UUID()]),
            RelayMessage(isUser: true, text: "口令二"),
        ]
        let own: (RelayMessage) -> Bool = { $0.isUser && $0.handoffCardIDs == nil }
        try check(MessageJump.next(in: messages, after: nil, where: own) == messages[0].id)
        try check(MessageJump.next(in: messages, after: messages[0].id, where: own) == messages[3].id)
        try check(MessageJump.next(in: messages, after: messages[3].id, where: own) == messages[0].id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-own" && $0.keys == "⌘⇧M" })
    }

    func messageJumpPreviousOwnSkipsHandoff() throws {
        // 上一条自己发的口令：还没跳过从最后一条口令算起，只认
        // 自己发的普通消息，交接消息和 AI 回复都跳过；第一条
        // 之前绕回最后一条。快捷键已登记。
        let messages = [
            RelayMessage(isUser: true, text: "口令一"),
            RelayMessage(isUser: false, text: "回复一"),
            RelayMessage(isUser: true, text: "交接", handoffCardIDs: [UUID()]),
            RelayMessage(isUser: true, text: "口令二"),
        ]
        let own: (RelayMessage) -> Bool = { $0.isUser && $0.handoffCardIDs == nil }
        try check(MessageJump.previous(in: messages, before: nil, where: own) == messages[3].id)
        try check(MessageJump.previous(in: messages, before: messages[3].id, where: own) == messages[0].id)
        try check(MessageJump.previous(in: messages, before: messages[0].id, where: own) == messages[3].id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-own" && $0.keys == "⌘⌥⇧M" })
    }

    func messageJumpNextHandoffOnlyCards() throws {
        // 下一条交接消息：只认带交接卡的消息，普通口令和 AI 回复
        // 都跳过；最后一条之后绕回第一条。快捷键已登记。
        let messages = [
            RelayMessage(isUser: true, text: "口令一"),
            RelayMessage(isUser: false, text: "交接一", handoffCardIDs: [UUID()]),
            RelayMessage(isUser: false, text: "回复一"),
            RelayMessage(isUser: true, text: "交接二", handoffCardIDs: [UUID(), UUID()]),
        ]
        let handoff: (RelayMessage) -> Bool = { $0.handoffCardIDs != nil }
        try check(MessageJump.next(in: messages, after: nil, where: handoff) == messages[1].id)
        try check(MessageJump.next(in: messages, after: messages[1].id, where: handoff) == messages[3].id)
        try check(MessageJump.next(in: messages, after: messages[3].id, where: handoff) == messages[1].id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-handoff" && $0.keys == "⌘⇧H" })
    }

    func messageJumpPreviousHandoffOnlyCards() throws {
        // 上一条交接消息：还没跳过从最后一条交接算起，只认带
        // 交接卡的消息，普通口令和 AI 回复都跳过；第一条之前
        // 绕回最后一条。快捷键已登记。
        let messages = [
            RelayMessage(isUser: true, text: "口令一"),
            RelayMessage(isUser: false, text: "交接一", handoffCardIDs: [UUID()]),
            RelayMessage(isUser: false, text: "回复一"),
            RelayMessage(isUser: true, text: "交接二", handoffCardIDs: [UUID(), UUID()]),
        ]
        let handoff: (RelayMessage) -> Bool = { $0.handoffCardIDs != nil }
        try check(MessageJump.previous(in: messages, before: nil, where: handoff) == messages[3].id)
        try check(MessageJump.previous(in: messages, before: messages[3].id, where: handoff) == messages[1].id)
        try check(MessageJump.previous(in: messages, before: messages[1].id, where: handoff) == messages[3].id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-handoff" && $0.keys == "⌘⌥⇧H" })
    }

    func messageJumpNextAttachmentSkipsEmpty() throws {
        // 下一条带附件的消息：只认真的带了附件的，空附件数组和
        // 没附件的都跳过；最后一条之后绕回第一条。快捷键已登记。
        let messages = [
            RelayMessage(isUser: true, text: "看截图",
                         attachments: [RelayAttachment(name: "登录页.png", isImage: true)]),
            RelayMessage(isUser: false, text: "回复一"),
            RelayMessage(isUser: true, text: "空附件", attachments: []),
            RelayMessage(isUser: false, text: "日志在这",
                         attachments: [RelayAttachment(name: "日志.txt", isImage: false)]),
        ]
        let attached: (RelayMessage) -> Bool = { !($0.attachments ?? []).isEmpty }
        try check(MessageJump.next(in: messages, after: nil, where: attached) == messages[0].id)
        try check(MessageJump.next(in: messages, after: messages[0].id, where: attached) == messages[3].id)
        try check(MessageJump.next(in: messages, after: messages[3].id, where: attached) == messages[0].id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-attachment" && $0.keys == "⌘⇧E" })
    }

    func messageJumpPreviousAttachmentSkipsEmpty() throws {
        // 上一条带附件的消息：还没跳过从最后一条带附件的算起，
        // 只认真的带了附件的，空附件数组和没附件的都跳过；
        // 第一条之前绕回最后一条。快捷键已登记。
        let messages = [
            RelayMessage(isUser: true, text: "看截图",
                         attachments: [RelayAttachment(name: "登录页.png", isImage: true)]),
            RelayMessage(isUser: false, text: "回复一"),
            RelayMessage(isUser: true, text: "空附件", attachments: []),
            RelayMessage(isUser: false, text: "日志在这",
                         attachments: [RelayAttachment(name: "日志.txt", isImage: false)]),
        ]
        let attached: (RelayMessage) -> Bool = { !($0.attachments ?? []).isEmpty }
        try check(MessageJump.previous(in: messages, before: nil, where: attached) == messages[3].id)
        try check(MessageJump.previous(in: messages, before: messages[3].id, where: attached) == messages[0].id)
        try check(MessageJump.previous(in: messages, before: messages[0].id, where: attached) == messages[3].id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-attachment" && $0.keys == "⌘⌥⇧E" })
    }

    func regenerateCurrentTurnShortcut() async throws {
        // ⌘⇧R 重新生成当前分支：没发过口令时不能重新生成、菜单
        // 项禁用；发过一轮后能重新生成，用户消息不重复写。
        // 快捷键已登记，敲“重新生成”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            let attempt = await attempts.next()
            return AgentReply(text: attempt == 1 ? "第一次。" : "第二次。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canRetryCurrentTurn)
        try check(!store.retryCurrentTurn())
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.canRetryCurrentTurn)
        try check(store.retryCurrentTurn())
        try await waitForTurns(store)
        try check(store.role?.messages.map(\.text) == ["核对退款规则", "第一次。", "第二次。"])
        try check(KeyboardShortcuts.all.contains { $0.id == "regenerate" && $0.keys == "⌘⇧R" })
        try check(KeyboardShortcuts.filter(query: "重新生成").contains { $0.id == "regenerate" })
    }

    func copyLastReplyShortcut() async throws {
        // ⌘⇧C 复制最后一条 AI 回复：还没发过口令时没有可复制的、
        // 菜单项禁用；发过一轮后取的就是那条回复原文。快捷键
        // 已登记，敲“复制”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "退款规则核对完了。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.lastAssistantReplyText == nil)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.lastAssistantReplyText == "退款规则核对完了。")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-last-reply" && $0.keys == "⌘⇧C" })
        try check(KeyboardShortcuts.filter(query: "复制").contains { $0.id == "copy-last-reply" })
    }

    func templatesShortcutRegistered() throws {
        // 管理口令模板的快捷键登记在一览表里，敲“模板”能查到。
        try check(KeyboardShortcuts.all.contains { $0.id == "templates" && $0.keys == "⌘⇧L" })
        try check(KeyboardShortcuts.filter(query: "模板").contains { $0.id == "templates" })
    }

    func panelShortcutsRegistered() throws {
        // 模型设置、快捷键一览、诊断日志的快捷键都登记在一览表里，
        // 按动作名能查到各自的键。
        try check(KeyboardShortcuts.all.contains { $0.id == "model-settings" && $0.keys == "⌘," })
        try check(KeyboardShortcuts.all.contains { $0.id == "shortcuts" && $0.keys == "⌘/" })
        try check(KeyboardShortcuts.all.contains { $0.id == "diagnostics" && $0.keys == "⌘⇧D" })
    }

    func stopAllShortcutRegistered() throws {
        // 停止全部轮次的 ⌘⌥. 登记在一览表里，敲“停止”时和
        // 停当前轮次的 ⌘. 一起查得到。
        try check(KeyboardShortcuts.all.contains { $0.id == "stop-all" && $0.keys == "⌘⌥." })
        try check(KeyboardShortcuts.filter(query: "停止").contains { $0.id == "stop-all" })
    }

    func exportConversationShortcutRegistered() throws {
        // 导出当前对话为 Markdown 的 ⌘⇧X 登记在一览表里，
        // 敲“导出”能查到。
        try check(KeyboardShortcuts.all.contains { $0.id == "export-conversation" && $0.keys == "⌘⇧X" })
        try check(KeyboardShortcuts.filter(query: "导出").contains { $0.id == "export-conversation" })
    }

    func visitHistoryRecordsAndTruncates() throws {
        // 访问历史：连续记同一格不重复，后退之后去新分支前进
        // 作废，删掉的分支后退时跳过，记满上限丢最旧的。
        let project = UUID()
        let a = VisitEntry(projectID: project, roleID: UUID())
        let b = VisitEntry(projectID: project, roleID: UUID())
        let c = VisitEntry(projectID: project, roleID: UUID())
        let d = VisitEntry(projectID: project, roleID: UUID())
        var history = VisitHistory()
        history.record(a)
        history.record(b)
        history.record(b)
        history.record(c)
        try check(history.entries == [a, b, c])
        try check(history.canGoBack { _ in true })
        try check(!history.canGoForward { _ in true })
        try check(history.goBack { _ in true } == b)
        try check(history.goBack { _ in true } == a)
        try check(history.goBack { _ in true } == nil)
        try check(history.goForward { _ in true } == b)
        history.record(d)
        try check(history.entries == [a, b, d])
        try check(!history.canGoForward { _ in true })
        var deleted = VisitHistory()
        deleted.record(a)
        deleted.record(c)
        deleted.record(b)
        try check(deleted.goBack { $0 != c } == a)
        var onlyDeleted = VisitHistory()
        onlyDeleted.record(c)
        onlyDeleted.record(b)
        try check(!onlyDeleted.canGoBack { $0 != c })
        var capped = VisitHistory()
        for _ in 0..<(VisitHistory.capacity + 5) {
            capped.record(VisitEntry(projectID: project, roleID: UUID()))
        }
        try check(capped.entries.count == VisitHistory.capacity)
        try check(KeyboardShortcuts.all.contains { $0.id == "visit-back" && $0.keys == "⌘[" })
        try check(KeyboardShortcuts.all.contains { $0.id == "visit-forward" && $0.keys == "⌘]" })
    }

    func visitBackForwardAcrossBranches() throws {
        // ⌘[ / ⌘] 后退前进：切分支记进历史，后退退回刚才看的，
        // 前进再跳回来；后退之后切去别的分支，前进作废；跨项目
        // 后退也退得回去。快捷键已登记。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        try check(!store.canGoBack)
        store.selectRole(developer.id)
        store.selectRole(tester.id)
        store.goBack()
        try check(store.selectedRoleID == developer.id)
        store.goBack()
        try check(store.selectedRoleID == business.id)
        try check(!store.canGoBack)
        try check(store.canGoForward)
        store.goForward()
        try check(store.selectedRoleID == developer.id)
        store.selectRole(tester.id)
        try check(!store.canGoForward)
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let firstProjectID = try require(store.selectedProjectID)
        store.addProject(name: "另一个", directory: other.path)
        try check(store.selectedProjectID != firstProjectID)
        store.goBack()
        try check(store.selectedProjectID == firstProjectID)
        try check(store.selectedRoleID == tester.id)
    }

    func reviewNextPendingCardPicksOldest() throws {
        // ⌘⇧P 审下一张待确认卡：全部项目里最老的一张先审，
        // 已撤销的不算；审的时候切到它所在的项目和接收分支，
        // pendingCardJump 记着这张卡等工作台弹详情。没有待
        // 确认卡时没有落点。快捷键已登记。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.nextPendingCardTarget == nil)
        try check(!store.reviewNextPendingCard())
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "新的", brief: "刚派的"))
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        store.addProject(name: "另一个", directory: other.path)
        let otherBusiness = try require(store.project?.business)
        let otherTester = try require(store.project?.roles.first { $0.kind == .tester })
        let cancelled = RelayCard(source: otherBusiness.id, target: otherTester.id,
                                  title: "撤掉的", brief: "不用审",
                                  created: Date().addingTimeInterval(-7200))
        store.saveCard(cancelled)
        store.cancelCard(cancelled.id)
        let oldest = RelayCard(source: otherBusiness.id, target: otherTester.id,
                               title: "最老的", brief: "先审这张",
                               created: Date().addingTimeInterval(-3600))
        store.saveCard(oldest)
        try check(store.pendingCardTotal == 2)
        try check(store.nextPendingCardTarget?.cardID == oldest.id)
        try check(store.reviewNextPendingCard())
        try check(store.selectedRoleID == otherTester.id)
        try check(store.pendingCardJump == oldest.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-next-pending" && $0.keys == "⌘⇧P" })
    }

    func copyLastPromptShortcut() async throws {
        // ⌘⌥⇧C 复制最后一条自己发的口令：还没发过时没有可
        // 复制的、菜单项禁用；发过两轮后取的是最后那条口令
        // 原文，不是 AI 回复。快捷键已登记。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.lastOwnPromptText == nil)
        try check(store.send("先核对退款规则"))
        try await waitForTurns(store)
        try check(store.send("再核对发票规则"))
        try await waitForTurns(store)
        try check(store.lastOwnPromptText == "再核对发票规则")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-last-prompt" && $0.keys == "⌘⌥⇧C" })
    }

    func starLastReplyShortcut() async throws {
        // ⌘⌥⇧S 收藏最后一条 AI 回复：还没发过口令时没有可
        // 收藏的；发过一轮后按一次星标上、再按一次取消，自己
        // 发的口令不跟着星标。快捷键已登记。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "退款规则核对完了。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.toggleStarLastReply())
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.toggleStarLastReply())
        try check(store.lastAssistantReply?.starred == true)
        try check(store.role?.messages.first?.starred == false)
        try check(store.toggleStarLastReply())
        try check(store.lastAssistantReply?.starred == false)
        try check(KeyboardShortcuts.all.contains { $0.id == "star-last-reply" && $0.keys == "⌘⌥⇧S" })
    }

    func quoteLastReplyShortcut() async throws {
        // ⌘⌥⇧Q 引用最后一条 AI 回复：还没发过口令时没有可
        // 引用的、菜单项禁用；发过一轮后最后一条回复就是那条，
        // 引用块按现成口径带上原文。快捷键已登记。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "退款规则核对完了。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.lastAssistantReply == nil)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        let reply = try require(store.lastAssistantReply)
        try check(MessageQuote.quote(reply.text) == "> 退款规则核对完了。")
        try check(KeyboardShortcuts.all.contains { $0.id == "quote-last-reply" && $0.keys == "⌘⌥⇧Q" })
    }

    func pinCurrentRoleShortcut() throws {
        // ⌘⌥⇧T 置顶当前分支：没建项目时没有可置顶的；建好后
        // 按一次当前分支置顶、再按一次取消，别的分支不受影响。
        // 快捷键已登记，敲“置顶”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.togglePinCurrentRole())
        store.addProject(name: "示例", directory: directory.path)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        try check(store.role?.pinned == false)
        try check(store.togglePinCurrentRole())
        try check(store.role?.pinned == true)
        try check(store.project?.role(developer.id)?.pinned == false)
        try check(store.togglePinCurrentRole())
        try check(store.role?.pinned == false)
        try check(KeyboardShortcuts.all.contains { $0.id == "pin-current" && $0.keys == "⌘⌥⇧T" })
        try check(KeyboardShortcuts.filter(query: "置顶").contains { $0.id == "pin-current" })
    }

    func markAllReadShortcut() async throws {
        // ⌘⌥⇧R 本项目全部标为已读：没有未读时菜单项禁用、
        // 按了什么都不做；攒了未读后一次清掉，再按一次没有
        // 可清的。快捷键已登记，敲“已读”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectUnreadCount == 0)
        try check(!store.markAllRead())
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        let business = try require(store.project?.business)
        store.markUnread(business.id)
        try check(store.currentProjectUnreadCount == 1)
        try check(store.markAllRead())
        try check(store.currentProjectUnreadCount == 0)
        try check(!store.markAllRead())
        try check(KeyboardShortcuts.all.contains { $0.id == "mark-all-read" && $0.keys == "⌘⌥⇧R" })
        try check(KeyboardShortcuts.filter(query: "已读").contains { $0.id == "mark-all-read" })
    }

    func duplicateCurrentRoleShortcut() throws {
        // ⌘⌥⇧N 复制当前分支：主业务分支不能复制、菜单项
        // 禁用；切到开发分支后按一次多出一支副本并落到副本
        // 上，⌘[ 能退回刚复制的那支。快捷键已登记。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canDuplicateCurrentRole)
        try check(!store.duplicateCurrentRole())
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.canDuplicateCurrentRole)
        let before = try require(store.project?.roles.count)
        try check(store.duplicateCurrentRole())
        try check(store.project?.roles.count == before + 1)
        try check(store.selectedRoleID != developer.id)
        try check(store.role?.name.hasSuffix("副本") == true)
        store.goBack()
        try check(store.selectedRoleID == developer.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "duplicate-current" && $0.keys == "⌘⌥⇧N" })
    }

    func archiveCurrentRoleShortcut() throws {
        // ⌘⌥⇧A 归档当前分支：主业务不能归档、菜单项禁用；
        // 开发分支还有待确认卡时归档被拦下并报错，卡撤销后
        // 按一次归档、再按一次恢复。快捷键已登记，敲“归档”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canToggleArchiveCurrentRole)
        try check(!store.toggleArchiveCurrentRole())
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.canToggleArchiveCurrentRole)
        let card = RelayCard(source: business.id, target: developer.id,
                             title: "还没审", brief: "先处理这张")
        store.saveCard(card)
        try check(!store.toggleArchiveCurrentRole())
        try check(store.errorMessage != nil)
        try check(store.role?.archived == false)
        store.cancelCard(card.id)
        try check(store.toggleArchiveCurrentRole())
        try check(store.role?.archived == true)
        try check(store.toggleArchiveCurrentRole())
        try check(store.role?.archived == false)
        try check(KeyboardShortcuts.all.contains { $0.id == "archive-current" && $0.keys == "⌘⌥⇧A" })
        try check(KeyboardShortcuts.filter(query: "归档").contains { $0.id == "archive-current" })
    }

    func roleSettingsShortcut() throws {
        // ⌘⌥, 打开当前分支设置：没建项目时没有可打开的、菜单
        // 项禁用；建好后请求一次计数加一，工作台看到就弹当前
        // 分支的设置表单。快捷键已登记，敲“设置”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.requestRoleSettings())
        try check(store.showRoleSettingsRequest == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.requestRoleSettings())
        try check(store.showRoleSettingsRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "role-settings" && $0.keys == "⌘⌥," })
        try check(KeyboardShortcuts.filter(query: "设置").contains { $0.id == "role-settings" })
    }

    func openProjectFinderShortcut() throws {
        // ⌘⌥⇧O 在 Finder 中打开当前项目目录：没建项目时没有
        // 可打开的、菜单项禁用；建好后给出的就是项目目录的
        // URL。快捷键已登记，敲“Finder”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectDirectoryURL == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectDirectoryURL?.path == store.project?.directory)
        try check(store.currentProjectDirectoryURL?.lastPathComponent == directory.lastPathComponent)
        try check(KeyboardShortcuts.all.contains { $0.id == "open-project-finder" && $0.keys == "⌘⌥⇧O" })
        try check(KeyboardShortcuts.filter(query: "Finder").contains { $0.id == "open-project-finder" })
    }

    func moveCurrentProjectShortcut() throws {
        // ⌘⌥⇧↑ / ⌘⌥⇧↓ 当前项目上移 / 下移：没建项目时
        // 两个方向都挪不动；当前项目在最后时只能上移，挪到
        // 最前后再上移什么都不做，选中项目不变。两个项目用
        // 不同目录，免得 addProject 选中已有项目不新建。
        // 快捷键已登记，敲“上移”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let first = directory.appending(path: "first")
        let second = directory.appending(path: "second")
        try FileManager.default.createDirectory(at: first, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: second, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canMoveCurrentProject(offset: -1))
        try check(!store.canMoveCurrentProject(offset: 1))
        try check(!store.moveCurrentProject(offset: -1))
        store.addProject(name: "甲", directory: first.path)
        store.addProject(name: "乙", directory: second.path)
        try check(store.data.projects.map(\.name) == ["甲", "乙"])
        try check(store.canMoveCurrentProject(offset: -1))
        try check(!store.canMoveCurrentProject(offset: 1))
        try check(!store.moveCurrentProject(offset: 1))
        try check(store.data.projects.map(\.name) == ["甲", "乙"])
        try check(store.moveCurrentProject(offset: -1))
        try check(store.data.projects.map(\.name) == ["乙", "甲"])
        try check(store.project?.name == "乙")
        try check(!store.canMoveCurrentProject(offset: -1))
        try check(store.canMoveCurrentProject(offset: 1))
        try check(KeyboardShortcuts.all.contains { $0.id == "move-project-up" && $0.keys == "⌘⌥⇧↑" })
        try check(KeyboardShortcuts.all.contains { $0.id == "move-project-down" && $0.keys == "⌘⌥⇧↓" })
        try check(KeyboardShortcuts.filter(query: "上移").contains { $0.id == "move-project-up" })
    }

    func projectSettingsShortcut() throws {
        // ⌘⌥⇧, 打开当前项目设置：没建项目时没有可打开的、
        // 菜单项禁用；建好后请求一次计数加一，工作台看到就
        // 弹当前项目的设置表单。快捷键已登记，敲“项目设置”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.requestProjectSettings())
        try check(store.showProjectSettingsRequest == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.requestProjectSettings())
        try check(store.showProjectSettingsRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "project-settings" && $0.keys == "⌘⌥⇧," })
        try check(KeyboardShortcuts.filter(query: "项目设置").contains { $0.id == "project-settings" })
    }

    func exportProjectShortcut() throws {
        // ⌘⌥⇧X 导出整个项目为 Markdown：没建项目时没有可
        // 导出的、菜单项禁用；建好后请求一次计数加一，工作
        // 台看到就弹现成的导出保存面板。快捷键已登记，敲
        // “导出整个项目”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.requestExportProject())
        try check(store.exportProjectRequest == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.requestExportProject())
        try check(store.exportProjectRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project" && $0.keys == "⌘⌥⇧X" })
        try check(KeyboardShortcuts.filter(query: "导出整个项目").contains { $0.id == "export-project" })
    }

    func copyProjectDirectoryShortcut() throws {
        // ⌘⌥⇧P 复制当前项目工作目录路径：没建项目时没有
        // 可复制的、菜单项禁用；建好后给出的就是存下来的
        // 项目目录，和 Finder 打开同一口径。快捷键已登记，
        // 敲“工作目录”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectDirectoryPath == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectDirectoryPath == store.project?.directory)
        try check(store.currentProjectDirectoryPath?.hasSuffix(directory.lastPathComponent) == true)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-directory" && $0.keys == "⌘⌥⇧P" })
        try check(KeyboardShortcuts.filter(query: "工作目录").contains { $0.id == "copy-project-directory" })
    }

    func starredOnlyShortcut() throws {
        // ⌘⌥⇧F 只看收藏：没建项目时没有可切换的、菜单项
        // 禁用；建好后请求一次计数加一、动作记成只看收藏，
        // 连按两次计数接着加（对话视图靠计数变化触发）。
        // 快捷键已登记，敲“只看收藏”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canToggleStarredOnly)
        try check(!store.requestToggleStarredOnly())
        try check(store.conversationHeaderRequest.counter == 0)
        try check(store.conversationHeaderRequest.action == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.canToggleStarredOnly)
        try check(store.requestToggleStarredOnly())
        try check(store.conversationHeaderRequest.counter == 1)
        try check(store.conversationHeaderRequest.action == .starredOnly)
        try check(store.requestToggleStarredOnly())
        try check(store.conversationHeaderRequest.counter == 2)
        try check(KeyboardShortcuts.all.contains { $0.id == "starred-only" && $0.keys == "⌘⌥⇧F" })
        try check(KeyboardShortcuts.filter(query: "只看收藏").contains { $0.id == "starred-only" })
    }

    func speakerFilterShortcut() throws {
        // ⌘⌥⇧V 切换发言人筛选：循环顺序全部 → 我的 →
        // AI 回复 → 交接 → 回到全部，和对话头菜单同一顺序；
        // 没建项目时没有可切换的，建好后请求记成发言人筛选。
        // 快捷键已登记，敲“发言人”能查到。
        try check(MessageSpeaker.all.next == .user)
        try check(MessageSpeaker.user.next == .assistant)
        try check(MessageSpeaker.assistant.next == .handoff)
        try check(MessageSpeaker.handoff.next == .all)
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canCycleSpeakerFilter)
        try check(!store.requestCycleSpeakerFilter())
        try check(store.conversationHeaderRequest.counter == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.canCycleSpeakerFilter)
        try check(store.requestCycleSpeakerFilter())
        try check(store.conversationHeaderRequest.counter == 1)
        try check(store.conversationHeaderRequest.action == .speakerFilter)
        try check(KeyboardShortcuts.all.contains { $0.id == "speaker-filter" && $0.keys == "⌘⌥⇧V" })
        try check(KeyboardShortcuts.filter(query: "发言人").contains { $0.id == "speaker-filter" })
    }

    func expandLongMessagesShortcut() async throws {
        // ⌘⌥⇧L 展开 / 收起全部长消息：对话里没有长消息时
        // 没有可展开的、菜单项禁用；发一条超长口令后能请求，
        // 动作记成展开长消息。快捷键已登记，敲“长消息”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canExpandLongMessages)
        try check(!store.requestToggleExpandLongMessages())
        try check(store.conversationHeaderRequest.counter == 0)
        try check(store.send(String(repeating: "长", count: MessageFold.threshold + 1)))
        try await waitForTurns(store)
        try check(store.canExpandLongMessages)
        try check(store.requestToggleExpandLongMessages())
        try check(store.conversationHeaderRequest.counter == 1)
        try check(store.conversationHeaderRequest.action == .expandLongMessages)
        try check(KeyboardShortcuts.all.contains { $0.id == "expand-long" && $0.keys == "⌘⌥⇧L" })
        try check(KeyboardShortcuts.filter(query: "长消息").contains { $0.id == "expand-long" })
    }

    func collapseOldDaysShortcut() throws {
        // ⌘⌥⇧D 折起 / 展开全部旧日子：只有今天的消息时
        // 没有可折的、菜单项禁用；有昨天的消息才算有旧
        // 日子。快捷键已登记，敲“旧日子”能查到。
        let calendar = Calendar.current
        let now = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 12, hour: 14, minute: 32)))
        let yesterday = try require(calendar.date(byAdding: .day, value: -1, to: now))
        try check(!DayCollapse.hasOldDay(in: [], now: now))
        try check(!DayCollapse.hasOldDay(in: [RelayMessage(isUser: true, text: "今天", created: now)], now: now))
        try check(DayCollapse.hasOldDay(in: [RelayMessage(isUser: true, text: "昨天", created: yesterday)], now: now))
        try check(DayCollapse.hasOldDay(in: [
            RelayMessage(isUser: true, text: "今天", created: now),
            RelayMessage(isUser: false, text: "昨天", created: yesterday),
        ], now: now))
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canCollapseOldDays)
        try check(!store.requestToggleCollapseOldDays())
        try check(store.conversationHeaderRequest.counter == 0)
        try check(KeyboardShortcuts.all.contains { $0.id == "collapse-old-days" && $0.keys == "⌘⌥⇧D" })
        try check(KeyboardShortcuts.filter(query: "旧日子").contains { $0.id == "collapse-old-days" })
    }

    func copyConversationShortcut() async throws {
        // ⌘⌥⇧W 复制当前对话全文：一条消息都没有时没有可
        // 复制的、菜单项禁用；发过一轮后能请求，动作记成
        // 复制对话。快捷键已登记，敲“复制当前对话”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canCopyConversation)
        try check(!store.requestCopyConversation())
        try check(store.conversationHeaderRequest.counter == 0)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.canCopyConversation)
        try check(store.requestCopyConversation())
        try check(store.conversationHeaderRequest.counter == 1)
        try check(store.conversationHeaderRequest.action == .copyConversation)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-conversation" && $0.keys == "⌘⌥⇧W" })
        try check(KeyboardShortcuts.filter(query: "复制当前对话").contains { $0.id == "copy-conversation" })
    }

    func addAttachmentShortcut() throws {
        // ⌘⌥⇧B 添加附件：没建项目时没有可添加的、菜单项
        // 禁用；建好后请求一次计数加一、动作记成添加附件；
        // 草稿附件满 8 个后不能再加、请求计数不动。快捷键
        // 已登记，敲“添加附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canAddAttachment)
        try check(!store.requestAddAttachment())
        try check(store.composerRequest.counter == 0)
        try check(store.composerRequest.action == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.canAddAttachment)
        try check(store.requestAddAttachment())
        try check(store.composerRequest.counter == 1)
        try check(store.composerRequest.action == .addAttachment)
        let roleID = try require(store.role?.id)
        for index in 1...AttachmentDraft.maximumCount {
            try store.addAttachment(to: roleID) {
                try AttachmentDraft(name: "附件\(index).txt", data: Data("x".utf8))
            }
        }
        try check(!store.canAddAttachment)
        try check(!store.requestAddAttachment())
        try check(store.composerRequest.counter == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "add-attachment" && $0.keys == "⌘⌥⇧B" })
        try check(KeyboardShortcuts.filter(query: "添加附件").contains { $0.id == "add-attachment" })
    }

    func composerPreviewShortcut() throws {
        // ⌘⌥V 预览 / 编辑输入框 Markdown：没建项目时没有
        // 可切换的、菜单项禁用；建好后请求一次计数加一、
        // 动作记成预览，连按两次计数接着加（对话视图靠
        // 计数变化触发）。快捷键已登记，敲“预览”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canToggleComposerPreview)
        try check(!store.requestToggleComposerPreview())
        try check(store.composerRequest.counter == 0)
        try check(store.composerRequest.action == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.canToggleComposerPreview)
        try check(store.requestToggleComposerPreview())
        try check(store.composerRequest.counter == 1)
        try check(store.composerRequest.action == .composerPreview)
        try check(store.requestToggleComposerPreview())
        try check(store.composerRequest.counter == 2)
        try check(KeyboardShortcuts.all.contains { $0.id == "composer-preview" && $0.keys == "⌘⌥V" })
        try check(KeyboardShortcuts.filter(query: "预览").contains { $0.id == "composer-preview" })
    }

    func clearDraftAttachmentsShortcut() throws {
        // ⌘⌥⇧⌫ 移除全部草稿附件：没建项目、或一张草稿
        // 都没有时没有可移除的、菜单项禁用；贴了两张后
        // 计数对得上、能请求，动作记成移除草稿附件（真正
        // 清掉由对话视图做，发送中会拦）。快捷键已登记，
        // 敲“草稿附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canClearDraftAttachments)
        try check(!store.requestClearDraftAttachments())
        try check(store.composerRequest.counter == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.draftAttachmentCount == 0)
        try check(!store.canClearDraftAttachments)
        try check(!store.requestClearDraftAttachments())
        let roleID = try require(store.role?.id)
        try store.addAttachment(to: roleID) { try AttachmentDraft(name: "a.txt", data: Data("a".utf8)) }
        try store.addAttachment(to: roleID) { try AttachmentDraft(name: "b.txt", data: Data("b".utf8)) }
        try check(store.draftAttachmentCount == 2)
        try check(store.canClearDraftAttachments)
        try check(store.requestClearDraftAttachments())
        try check(store.composerRequest.counter == 1)
        try check(store.composerRequest.action == .clearDraftAttachments)
        try check(KeyboardShortcuts.all.contains { $0.id == "clear-draft-attachments" && $0.keys == "⌘⌥⇧⌫" })
        try check(KeyboardShortcuts.filter(query: "草稿附件").contains { $0.id == "clear-draft-attachments" })
    }

    func clearQueueShortcut() async throws {
        // ⌘⌥⇧K 清空排队消息：没建项目、或一条都没排时
        // 没有可清空的、菜单项禁用；第一轮跑着时排两句，
        // 计数对得上、一次全清掉，本轮结束也不会再发。
        // 快捷键已登记，敲“排队”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            if await attempts.next() == 1 { try await Task.sleep(for: .milliseconds(300)) }
            return AgentReply(text: "已完成。")
        }
        try check(store.currentQueuedCount == 0)
        try check(!store.canClearQueue)
        try check(!store.clearCurrentQueue())
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentQueuedCount == 0)
        let roleID = try require(store.role?.id)
        try check(store.send("第一句"))
        try check(store.send("第二句"))
        try check(store.send("第三句"))
        try check(store.currentQueuedCount == 2)
        try check(store.canClearQueue)
        try check(store.clearCurrentQueue())
        try check(store.currentQueuedCount == 0)
        try check(!store.clearCurrentQueue())
        try await waitForTurns(store)
        let userMessages = store.project?.role(roleID)?.messages.filter(\.isUser) ?? []
        try check(userMessages.map(\.text) == ["第一句"])
        try check(KeyboardShortcuts.all.contains { $0.id == "clear-queue" && $0.keys == "⌘⌥⇧K" })
        try check(KeyboardShortcuts.filter(query: "排队").contains { $0.id == "clear-queue" })
    }

    func refreshSessionShortcut() throws {
        // ⌘⌥R 刷新当前分支会话：没建项目、或还没绑原生
        // 会话时没有可刷的、菜单项禁用；绑上会话后能
        // 请求，动作记成刷新会话；解除绑定后又不能刷、
        // 请求计数不动。快捷键已登记，敲“刷新”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canRefreshSession)
        try check(!store.requestRefreshSession())
        try check(store.composerRequest.counter == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canRefreshSession)
        try check(!store.requestRefreshSession())
        var role = try require(store.role)
        role.sessionID = UUID().uuidString
        try check(store.saveRole(role))
        try check(store.canRefreshSession)
        try check(store.requestRefreshSession())
        try check(store.composerRequest.counter == 1)
        try check(store.composerRequest.action == .refreshSession)
        role = try require(store.role)
        role.sessionID = nil
        try check(store.saveRole(role))
        try check(!store.canRefreshSession)
        try check(!store.requestRefreshSession())
        try check(store.composerRequest.counter == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "refresh-session" && $0.keys == "⌘⌥R" })
        try check(KeyboardShortcuts.filter(query: "刷新").contains { $0.id == "refresh-session" })
    }

    func openProjectTerminalShortcut() throws {
        // ⌘⌥T 在终端中打开当前项目目录：没建项目时没有
        // 可打开的、菜单项禁用；建好后能打开，给出的
        // 就是项目目录，和 Finder 打开同一口径。快捷键
        // 已登记，敲“终端”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canOpenProjectInTerminal)
        try check(store.currentProjectDirectoryURL == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.canOpenProjectInTerminal)
        try check(store.currentProjectDirectoryURL?.path == directory.path)
        try check(KeyboardShortcuts.all.contains { $0.id == "open-project-terminal" && $0.keys == "⌘⌥T" })
        try check(KeyboardShortcuts.filter(query: "终端").contains { $0.id == "open-project-terminal" })
    }

    func copyProjectNameShortcut() throws {
        // ⌘⌥N 复制当前项目名：没建项目时没有可复制的、
        // 菜单项禁用；建好后给出的就是项目名，切到另
        // 一个项目给出的跟着换。快捷键已登记，敲“项目名”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectName == nil)
        store.addProject(name: "示例项目", directory: directory.path)
        try check(store.currentProjectName == "示例项目")
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        store.addProject(name: "另一个项目", directory: other.path)
        try check(store.currentProjectName == "另一个项目")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-name" && $0.keys == "⌘⌥N" })
        try check(KeyboardShortcuts.filter(query: "项目名").contains { $0.id == "copy-project-name" })
    }

    func copyGitBranchShortcut() throws {
        // ⌘⌥G 复制当前项目 Git 分支名：没建项目、或项目
        // 目录不是 Git 仓库时没有可复制的、菜单项禁用；
        // 目录里有 .git/HEAD 后给出的就是当前分支名，
        // 外部切了分支（HEAD 改了）给出的跟着换。快捷键
        // 已登记，敲“分支名”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectGitBranch == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectGitBranch == nil)
        let gitDirectory = directory.appending(path: ".git")
        try FileManager.default.createDirectory(at: gitDirectory, withIntermediateDirectories: true)
        let head = gitDirectory.appending(path: "HEAD")
        try "ref: refs/heads/ux/usability-88\n".write(to: head, atomically: true, encoding: .utf8)
        try check(store.currentProjectGitBranch == "ux/usability-88")
        try "ref: refs/heads/main\n".write(to: head, atomically: true, encoding: .utf8)
        try check(store.currentProjectGitBranch == "main")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-git-branch" && $0.keys == "⌘⌥G" })
        try check(KeyboardShortcuts.filter(query: "分支名").contains { $0.id == "copy-git-branch" })
    }

    func copyProjectMarkdownShortcut() async throws {
        // ⌘⌥W 复制整个项目为 Markdown：没建项目时没有
        // 可复制的、菜单项禁用；建好后给出的就是导出
        // 整个项目同一份内容，项目名、工作目录、分支
        // 和对话都在里面。快捷键已登记，敲“整个项目”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "方案已定。")
        }
        try check(store.currentProjectMarkdown() == nil)
        store.addProject(name: "示例项目", directory: directory.path)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        let markdown = try require(store.currentProjectMarkdown())
        try check(markdown.contains("# 示例项目"))
        try check(markdown.contains("工作目录：\(directory.path)"))
        try check(markdown.contains("核对退款规则"))
        try check(markdown.contains("方案已定。"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-markdown" && $0.keys == "⌘⌥W" })
        try check(KeyboardShortcuts.filter(query: "整个项目").contains { $0.id == "copy-project-markdown" })
    }

    func cycleAppearanceShortcut() throws {
        // ⌘⌥D 循环切换外观：跟随系统 → 浅色 → 深色 →
        // 回到跟随系统，顺序和“显示”菜单三档一致，
        // 连按三下回到原档。快捷键已登记，敲“外观”
        // 能查到。
        try check(AppearancePreference.system.next == .light)
        try check(AppearancePreference.light.next == .dark)
        try check(AppearancePreference.dark.next == .system)
        try check(AppearancePreference.system.next.next.next == .system)
        try check(AppearancePreference.allCases.map(\.next.title) == ["浅色", "深色", "跟随系统"])
        try check(KeyboardShortcuts.all.contains { $0.id == "cycle-appearance" && $0.keys == "⌘⌥D" })
        try check(KeyboardShortcuts.filter(query: "外观").contains { $0.id == "cycle-appearance" })
    }

    func copyRoleNameShortcut() throws {
        // ⌘⌥B 复制当前分支名：没建项目时没有可复制的、
        // 菜单项禁用；建好后给出的就是当前分支名，切到
        // 别的分支给出的跟着换。快捷键已登记，敲“分支名”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleName == nil)
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.role)
        try check(store.currentRoleName == business.name)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.currentRoleName == developer.name)
        try check(store.currentRoleName != business.name)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-name" && $0.keys == "⌘⌥B" })
        try check(KeyboardShortcuts.filter(query: "分支名").contains { $0.id == "copy-role-name" })
    }

    func copyRoleConfigShortcut() throws {
        // ⌘⌥C 复制当前分支配置：没建项目时没有可复制的、
        // 菜单项禁用；建好后给出的就是侧边栏右键复制配置
        // 同一份文本，分支名、角色、提供方、模型都在里面，
        // 切分支给出的跟着换。快捷键已登记，敲“配置”能
        // 查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleConfigText() == nil)
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.role)
        let text = try require(store.currentRoleConfigText())
        try check(text == RoleConfigText.summary(for: business))
        try check(text.contains("分支：\(business.name)"))
        try check(text.contains("角色：\(business.kind.title)"))
        try check(text.contains("提供方：\(business.provider.title)"))
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.currentRoleConfigText()?.contains("分支：\(developer.name)") == true)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-config" && $0.keys == "⌘⌥C" })
        try check(KeyboardShortcuts.filter(query: "配置").contains { $0.id == "copy-role-config" })
    }

    func copyRoleSessionShortcut() throws {
        // ⌘⌥S 复制当前分支会话 ID：没建项目、或还没绑
        // 原生会话时没有可复制的、菜单项禁用；绑上后给出
        // 的就是去掉首尾空白的 ID，解除绑定后又没有可
        // 复制的。快捷键已登记，敲“会话 ID”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleSessionID == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleSessionID == nil)
        var role = try require(store.role)
        let sessionID = UUID().uuidString
        role.sessionID = " \(sessionID) "
        try check(store.saveRole(role))
        try check(store.currentRoleSessionID == sessionID.lowercased())
        role = try require(store.role)
        role.sessionID = nil
        try check(store.saveRole(role))
        try check(store.currentRoleSessionID == nil)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-session" && $0.keys == "⌘⌥S" })
        try check(KeyboardShortcuts.filter(query: "会话 ID").contains { $0.id == "copy-role-session" })
    }

    func markCurrentUnreadShortcut() async throws {
        // ⌘⌥U 标当前分支未读：没建项目、或一条消息都
        // 没有时不能标、菜单项禁用；发过一轮、未读为零
        // 时能标，标完最后一条算未读，再标一次不越标
        // 越多。快捷键已登记，敲“标为未读”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "方案已定。")
        }
        try check(!store.canMarkCurrentUnread)
        try check(!store.markCurrentUnread())
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canMarkCurrentUnread)
        try check(!store.markCurrentUnread())
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.role?.unreadCount == 0)
        try check(store.canMarkCurrentUnread)
        try check(store.markCurrentUnread())
        try check(store.role?.unreadCount == 1)
        try check(!store.canMarkCurrentUnread)
        try check(!store.markCurrentUnread())
        try check(store.role?.unreadCount == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "mark-current-unread" && $0.keys == "⌘⌥U" })
        try check(KeyboardShortcuts.filter(query: "标为未读").contains { $0.id == "mark-current-unread" })
    }

    func jumpFirstUnreadShortcut() async throws {
        // ⌘⌥J 跳到第一条未读：没建项目、或当前分支没有
        // 未读分隔线时没有可跳的、菜单项禁用；点开有
        // 未读的分支后分隔线记在第一条未读上，视图滚
        // 完清掉跳转目标，再按一次还能跳回去，落点就是
        // 分隔线那条。快捷键已登记，敲“第一条未读”能
        // 查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "方案已定。")
        }
        try check(!store.canJumpToFirstUnread)
        try check(!store.jumpToFirstUnread())
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canJumpToFirstUnread)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        let business = try require(store.role)
        let last = try require(business.messages.last)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(!store.canJumpToFirstUnread)
        store.markUnread(business.id)
        store.selectRole(business.id)
        try check(store.unreadDividerID == last.id)
        try check(store.canJumpToFirstUnread)
        store.jumpToMessageID = nil
        try check(store.jumpToFirstUnread())
        try check(store.jumpToMessageID == last.id)
        store.selectRole(developer.id)
        try check(!store.canJumpToFirstUnread)
        try check(!store.jumpToFirstUnread())
        try check(KeyboardShortcuts.all.contains { $0.id == "jump-first-unread" && $0.keys == "⌘⌥J" })
        try check(KeyboardShortcuts.filter(query: "第一条未读").contains { $0.id == "jump-first-unread" })
    }

    func exportBackupShortcut() throws {
        // ⌘⌥E 导出数据备份：一个项目都没有时导出来是空的、
        // 菜单项禁用；建好项目后能导。快捷键已登记，敲
        // “导出数据备份”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canExportBackup)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.canExportBackup)
        try check(KeyboardShortcuts.all.contains { $0.id == "export-backup" && $0.keys == "⌘⌥E" })
        try check(KeyboardShortcuts.filter(query: "导出数据备份").contains { $0.id == "export-backup" })
    }

    func importBackupShortcut() throws {
        // ⌘⌥O 从备份恢复：没数据时正是要恢复的时候，
        // 菜单项不禁用，选完文件还有确认框。快捷键已
        // 登记，敲“从备份恢复”能查到。
        try check(KeyboardShortcuts.all.contains { $0.id == "import-backup" && $0.keys == "⌘⌥O" })
        try check(KeyboardShortcuts.filter(query: "从备份恢复").contains { $0.id == "import-backup" })
    }

    func toggleHandoffTabShortcut() throws {
        // ⌘⌥H 切换交接面板页签：没建项目时不能切、菜单项
        // 禁用；建好后待处理和记录来回切，面板藏着时先
        // 打开再切，按下去看得见切到哪页。快捷键已登记，
        // 敲“交接面板”能查到。
        defer { UserDefaults.standard.removeObject(forKey: HandoffPaneVisibility.defaultsKey) }
        UserDefaults.standard.removeObject(forKey: HandoffPaneVisibility.defaultsKey)
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canToggleHandoffTab)
        try check(!store.toggleHandoffTab())
        try check(!store.showHandoffHistory)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.canToggleHandoffTab)
        store.toggleHandoffPane()
        try check(!store.showHandoffPane)
        try check(store.toggleHandoffTab())
        try check(store.showHandoffHistory)
        try check(store.showHandoffPane)
        try check(store.toggleHandoffTab())
        try check(!store.showHandoffHistory)
        try check(KeyboardShortcuts.all.contains { $0.id == "toggle-handoff-tab" && $0.keys == "⌘⌥H" })
        try check(KeyboardShortcuts.filter(query: "交接面板").contains { $0.id == "toggle-handoff-tab" })
    }

    func copyProjectNoteShortcut() throws {
        // ⌘⌥P 复制当前项目备注：没建项目、或没写备注时
        // 没有可复制的、菜单项禁用；写了备注给出的就是
        // 去掉首尾空白的备注，改成只有空白后又没有。
        // 快捷键已登记，敲“项目备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectNote == nil)
        store.addProject(name: "示例", directory: directory.path, note: " 大众三期 ")
        try check(store.currentProjectNote == "大众三期")
        let project = try require(store.project)
        try check(store.saveProject(project.id, name: project.name,
                                    directory: project.directory, note: "SCR 管理系统"))
        try check(store.currentProjectNote == "SCR 管理系统")
        try check(store.saveProject(project.id, name: project.name,
                                    directory: project.directory, note: "  "))
        try check(store.currentProjectNote == nil)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-note" && $0.keys == "⌘⌥P" })
        try check(KeyboardShortcuts.filter(query: "项目备注").contains { $0.id == "copy-project-note" })
    }

    func copyRoleNoteShortcut() throws {
        // ⌘⌥A 复制当前分支备注：没建项目、或没写备注时
        // 没有可复制的、菜单项禁用；写了备注给出的就是
        // 去掉首尾空白的备注，切到没写备注的分支又没有。
        // 快捷键已登记，敲“分支备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleNote == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleNote == nil)
        var role = try require(store.role)
        role.note = " 只维护主 PRD "
        try check(store.saveRole(role))
        try check(store.currentRoleNote == "只维护主 PRD")
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.currentRoleNote == nil)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-note" && $0.keys == "⌘⌥A" })
        try check(KeyboardShortcuts.filter(query: "分支备注").contains { $0.id == "copy-role-note" })
    }

    func starLastPromptShortcut() async throws {
        // ⌘⌥F 收藏最后一条自己发的口令：还没发过口令时没有
        // 可收藏的；发过一轮后按一次星标上、再按一次取消，
        // AI 回复不跟着星标。快捷键已登记，敲“收藏最后一条
        // 自己发的口令”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "退款规则核对完了。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.lastOwnPrompt == nil)
        try check(!store.toggleStarLastPrompt())
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.toggleStarLastPrompt())
        try check(store.lastOwnPrompt?.starred == true)
        try check(store.lastAssistantReply?.starred == false)
        try check(store.toggleStarLastPrompt())
        try check(store.lastOwnPrompt?.starred == false)
        try check(KeyboardShortcuts.all.contains { $0.id == "star-last-prompt" && $0.keys == "⌘⌥F" })
        try check(KeyboardShortcuts.filter(query: "收藏最后一条自己发的口令").contains { $0.id == "star-last-prompt" })
    }

    func quoteLastPromptShortcut() async throws {
        // ⌘⌥Q 引用最后一条自己发的口令：还没发过口令时没有
        // 可引用的、请求不发；发过一轮后请求发出去，引用块
        // 按现成口径带上口令原文。快捷键已登记，敲“引用最后
        // 一条自己发的口令”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.requestQuoteLastPrompt())
        try check(store.lastMessageRequest.counter == 0)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.requestQuoteLastPrompt())
        try check(store.lastMessageRequest.counter == 1)
        try check(store.lastMessageRequest.action == .quoteLastPrompt)
        let prompt = try require(store.lastOwnPrompt)
        try check(MessageQuote.quote(prompt.text) == "> 核对退款规则")
        try check(KeyboardShortcuts.all.contains { $0.id == "quote-last-prompt" && $0.keys == "⌘⌥Q" })
        try check(KeyboardShortcuts.filter(query: "引用最后一条自己发的口令").contains { $0.id == "quote-last-prompt" })
    }

    func saveLastReplyShortcut() async throws {
        // ⌘⌥X 保存最后一条 AI 回复为文件：还没发过口令时
        // 没有可保存的、请求不发；发过一轮后请求发出去，
        // 默认文件名取回复第一行。快捷键已登记，敲“保存最后
        // 一条 AI 回复”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "退款方案\n先核对订单。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.requestSaveLastReply())
        try check(store.lastMessageRequest.counter == 0)
        try check(store.send("给退款方案"))
        try await waitForTurns(store)
        try check(store.requestSaveLastReply())
        try check(store.lastMessageRequest.counter == 1)
        try check(store.lastMessageRequest.action == .saveLastReply)
        let reply = try require(store.lastAssistantReply)
        try check(MessageCopy.replyFilename(reply: reply.text).hasPrefix("退款方案"))
        try check(KeyboardShortcuts.all.contains { $0.id == "save-last-reply" && $0.keys == "⌘⌥X" })
        try check(KeyboardShortcuts.filter(query: "保存最后一条 AI 回复").contains { $0.id == "save-last-reply" })
    }

    func editLastPromptShortcut() async throws {
        // ⌘⌥L 编辑最后一条自己发的口令：还没发过口令时不能
        // 编辑、请求不发；发过纯文本口令后能编辑、请求发
        // 出去；最后一条带附件时不能编辑，免得改了文字附件
        // 丢了。快捷键已登记，敲“编辑最后一条自己发的口令”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canEditLastPrompt)
        try check(!store.requestEditLastPrompt())
        try check(store.send("核对退款规责"))
        try await waitForTurns(store)
        try check(store.canEditLastPrompt)
        try check(store.requestEditLastPrompt())
        try check(store.lastMessageRequest.action == .editLastPrompt)
        let roleID = try require(store.selectedRoleID)
        try store.addAttachment(to: roleID) { try AttachmentDraft(name: "日志.txt", data: Data("日志".utf8)) }
        try check(store.send("看这份日志"))
        try await waitForTurns(store)
        try check(!store.canEditLastPrompt)
        try check(!store.requestEditLastPrompt())
        try check(KeyboardShortcuts.all.contains { $0.id == "edit-last-prompt" && $0.keys == "⌘⌥L" })
        try check(KeyboardShortcuts.filter(query: "编辑最后一条自己发的口令").contains { $0.id == "edit-last-prompt" })
    }

    func saveLastPromptAsTemplateShortcut() async throws {
        // ⌘⌥K 把最后一条口令存为常用口令：还没发过口令时
        // 不能存；发过带引用块的口令后能存，存进去的正文
        // 剥掉引用块、标题用正文首行；存过之后不能再存
        // 同一句。快捷键已登记，敲“存为常用口令”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canSaveLastPromptAsTemplate)
        try check(!store.saveLastPromptAsTemplate())
        try check(store.send("> 旧回复\n核对退款规则"))
        try await waitForTurns(store)
        try check(store.canSaveLastPromptAsTemplate)
        try check(store.saveLastPromptAsTemplate())
        try check(store.data.promptTemplates.count == 1)
        try check(store.data.promptTemplates.first?.title == "核对退款规则")
        try check(store.data.promptTemplates.first?.body == "核对退款规则")
        try check(!store.canSaveLastPromptAsTemplate)
        try check(!store.saveLastPromptAsTemplate())
        try check(KeyboardShortcuts.all.contains { $0.id == "save-last-prompt-template" && $0.keys == "⌘⌥K" })
        try check(KeyboardShortcuts.filter(query: "存为常用口令").contains { $0.id == "save-last-prompt-template" })
    }

    func goToBusinessShortcut() throws {
        // ⌘⌥0 回到主业务分支：没建项目时没有可回的；建好后
        // 落点就是主业务，再按什么都不做；切到开发后能回，
        // 回来后 ⌘[ 还能退回开发。快捷键已登记，敲“回到
        // 主业务”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canGoToBusiness)
        try check(!store.goToBusinessRole())
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        try check(store.selectedRoleID == business.id)
        try check(!store.canGoToBusiness)
        try check(!store.goToBusinessRole())
        store.selectRole(developer.id)
        try check(store.canGoToBusiness)
        try check(store.goToBusinessRole())
        try check(store.selectedRoleID == business.id)
        try check(store.canGoBack)
        store.goBack()
        try check(store.selectedRoleID == developer.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "go-business" && $0.keys == "⌘⌥0" })
        try check(KeyboardShortcuts.filter(query: "回到主业务").contains { $0.id == "go-business" })
    }

    func cycleModelPreviousShortcut() throws {
        // ⌘⌥- 上一个模型：列表里往前退一位、到了开头绕回
        // 最后一个、当前不在列表里从最后一个开始；店里切
        // 过头能退回来。快捷键已登记，敲“上一个模型”能查到。
        let choices = ["a", "b", "c"].map { ModelChoice(selection: ModelSelection(model: $0), title: $0) }
        try check(ModelCycle.previous(choices: choices, current: ModelSelection(model: "b"))?.title == "a")
        try check(ModelCycle.previous(choices: choices, current: ModelSelection(model: "a"))?.title == "c")
        try check(ModelCycle.previous(choices: choices, current: ModelSelection(model: "不在列表"))?.title == "c")
        try check(ModelCycle.previous(choices: [], current: ModelSelection()) == nil)
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "收到。")
        }
        let connection = ModelConnection(
            name: "测试网关", endpoint: "http://127.0.0.1:8081/v1",
            discoveredModels: ["model-a", "model-b"], enabledModels: ["model-a", "model-b"])
        try store.saveConnection(connection, key: "")
        store.addProject(name: "样本项目", directory: directory.path)
        var business = try require(store.role)
        business.provider = .compatible
        business.modelConnectionID = connection.id
        business.model = "model-b"
        try check(store.saveRole(business))
        store.cycleModelPrevious()
        try check(store.role?.model == "model-a")
        store.cycleModelPrevious()
        try check(store.role?.model == "model-b")
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-model" && $0.keys == "⌘⌥-" })
        try check(KeyboardShortcuts.filter(query: "上一个模型").contains { $0.id == "prev-model" })
    }

    func toggleEnterSendsShortcut() throws {
        // ⌘⌥↩ 切换回车发送：按一次切到 ⌘+回车发送、偏好
        // 跟着存，再按一次切回来。快捷键已登记，敲“切换
        // 回车发送”能查到。测完把偏好恢复原样。
        let original = UserDefaults.standard.string(forKey: SendKeyPreference.defaultsKey)
        defer {
            if let original {
                UserDefaults.standard.set(original, forKey: SendKeyPreference.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: SendKeyPreference.defaultsKey)
            }
        }
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.setEnterSends(true)
        try check(!store.toggleEnterSends())
        try check(!store.enterSends)
        try check(!SendKeyPreference.load())
        try check(store.toggleEnterSends())
        try check(store.enterSends)
        try check(SendKeyPreference.load())
        try check(KeyboardShortcuts.all.contains { $0.id == "toggle-enter-sends" && $0.keys == "⌘⌥↩" })
        try check(KeyboardShortcuts.filter(query: "切换回车发送").contains { $0.id == "toggle-enter-sends" })
    }

    func copyLastReplyPlainShortcut() async throws {
        // ⌘⌥Y 复制最后一条回复为纯文本：还没回复时没有可
        // 复制的；回复带 Markdown 标记时纯文本去掉标记只留
        // 文字。快捷键已登记，敲“纯文本”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "## 结论\n**完成**，见 `报告.md`。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.lastAssistantReplyPlainText == nil)
        store.send("汇报一下")
        try await waitForTurns(store)
        try check(store.lastAssistantReplyPlainText == "结论\n完成，见 报告.md。")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-last-reply-plain" && $0.keys == "⌘⌥Y" })
        try check(KeyboardShortcuts.filter(query: "纯文本").contains { $0.id == "copy-last-reply-plain" })
    }

    func exportConversationPDFShortcut() throws {
        // ⌘⌥⇧Y 导出当前对话为 PDF：没选分支时请求不发；
        // 选了分支请求计数加一，对话视图看到就弹保存面板。
        // 快捷键已登记，敲“导出当前对话为 PDF”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.requestExportConversationPDF())
        try check(store.exportConversationPDFRequest == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.requestExportConversationPDF())
        try check(store.exportConversationPDFRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "export-conversation-pdf" && $0.keys == "⌘⌥⇧Y" })
        try check(KeyboardShortcuts.filter(query: "导出当前对话为 PDF").contains { $0.id == "export-conversation-pdf" })
    }

    func copyRoleModelShortcut() throws {
        // ⌘⇧B 复制当前分支模型名：没建项目或模型为空时
        // 没有可复制的；设上模型后给出的就是去掉首尾空白
        // 的模型名。快捷键已登记，敲“模型名”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleModelName == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleModelName == nil)
        try store.saveNativeModels(["gpt-5"], for: .codex)
        var business = try require(store.role)
        business.model = " gpt-5 "
        try check(store.saveRole(business))
        try check(store.currentRoleModelName == "gpt-5")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-model" && $0.keys == "⌘⇧B" })
        try check(KeyboardShortcuts.filter(query: "模型名").contains { $0.id == "copy-role-model" })
    }

    func markCurrentReadShortcut() async throws {
        // ⌘⌥⇧I 把当前分支标为已读：没未读时什么都不做；
        // 标成未读后能一次清掉，只清这一支。快捷键已
        // 登记，敲“标为已读”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canMarkCurrentRead)
        try check(!store.markCurrentRead())
        store.addProject(name: "示例", directory: directory.path)
        try check(store.send("汇报一下"))
        try await waitForTurns(store)
        try check(!store.canMarkCurrentRead)
        try check(store.markCurrentUnread())
        try check(store.canMarkCurrentRead)
        try check(store.markCurrentRead())
        try check(store.role?.unreadCount == 0)
        try check(!store.markCurrentRead())
        try check(KeyboardShortcuts.all.contains { $0.id == "mark-current-read" && $0.keys == "⌘⌥⇧I" })
        try check(KeyboardShortcuts.filter(query: "标为已读").contains { $0.id == "mark-current-read" })
    }

    func copyCurrentDraftShortcut() throws {
        // ⌘⌥⇧G 复制当前分支草稿：没草稿或只有空白时没有
        // 可复制的；存了草稿后给出的就是原文、不 trim。
        // 快捷键已登记，敲“草稿”能查到。测完恢复原草稿。
        let original = UserDefaults.standard.dictionary(forKey: ComposerDrafts.defaultsKey)
        defer {
            if let original {
                UserDefaults.standard.set(original, forKey: ComposerDrafts.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: ComposerDrafts.defaultsKey)
            }
        }
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        ComposerDrafts.save([:])
        try check(store.currentDraftText == nil)
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.role)
        try check(store.currentDraftText == nil)
        ComposerDrafts.save([business.id: "   "])
        try check(store.currentDraftText == nil)
        ComposerDrafts.save([business.id: " 先查第一阶段 "])
        try check(store.currentDraftText == " 先查第一阶段 ")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-current-draft" && $0.keys == "⌘⌥⇧G" })
        try check(KeyboardShortcuts.filter(query: "草稿").contains { $0.id == "copy-current-draft" })
    }

    func exportHandoffRecordsShortcut() throws {
        // ⌘⇧O 导出全部交接记录：没建项目或一张卡都没有
        // 时请求不发；有卡后请求计数加一，对话视图看到就
        // 弹保存面板。快捷键已登记，敲“交接记录”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.handoffRecordCount == 0)
        try check(!store.requestExportHandoffRecords())
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.requestExportHandoffRecords())
        try check(store.exportHandoffRecordsRequest == 0)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "落地登录", brief: "实现登录表单"))
        try check(store.handoffRecordCount == 1)
        try check(store.requestExportHandoffRecords())
        try check(store.exportHandoffRecordsRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "export-handoff-records" && $0.keys == "⌘⇧O" })
        try check(KeyboardShortcuts.filter(query: "交接记录").contains { $0.id == "export-handoff-records" })
    }

    func clearCurrentConversationShortcut() async throws {
        // ⌘⌥⇧Z 清空当前对话：没建项目或没消息时请求不发；
        // 发过一轮后能请求，对话视图看到就弹确认框，确认
        // 后走 clearMessages 真的清掉。快捷键已登记，敲
        // “清空当前对话”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canClearCurrentConversation)
        try check(!store.requestClearCurrentConversation())
        store.addProject(name: "示例", directory: directory.path)
        try check(!store.canClearCurrentConversation)
        try check(store.send("汇报一下"))
        try await waitForTurns(store)
        try check(store.canClearCurrentConversation)
        try check(store.requestClearCurrentConversation())
        try check(store.clearCurrentConversationRequest == 1)
        let business = try require(store.role)
        try check(store.clearMessages(for: business.id))
        try check(store.role?.messages.isEmpty == true)
        try check(!store.canClearCurrentConversation)
        try check(KeyboardShortcuts.all.contains { $0.id == "clear-current-conversation" && $0.keys == "⌘⌥⇧Z" })
        try check(KeyboardShortcuts.filter(query: "清空当前对话").contains { $0.id == "clear-current-conversation" })
    }

    func toggleTurnNotificationsShortcut() throws {
        // ⌘⇧I 切换轮次完成通知：默认开，按一次关掉并存盘，
        // 再按打开。快捷键已登记，敲“切换轮次完成通知”
        // 能查到。测完恢复原偏好。
        let previous = UserDefaults.standard.object(forKey: TurnNotificationPreference.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: TurnNotificationPreference.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: TurnNotificationPreference.defaultsKey)
            }
        }
        UserDefaults.standard.removeObject(forKey: TurnNotificationPreference.defaultsKey)
        try check(TurnNotificationPreference.load())
        try check(!TurnNotificationPreference.toggle())
        try check(!TurnNotificationPreference.load())
        try check(TurnNotificationPreference.toggle())
        try check(TurnNotificationPreference.load())
        try check(KeyboardShortcuts.all.contains { $0.id == "toggle-turn-notifications" && $0.keys == "⌘⇧I" })
        try check(KeyboardShortcuts.filter(query: "切换轮次完成通知").contains { $0.id == "toggle-turn-notifications" })
    }

    func toggleFailureOnlyNotificationsShortcut() throws {
        // ⌘⇧Q 切换只在失败时发通知：默认成功失败都发，
        // 按一次切到只报失败并存盘，再按切回来。快捷键
        // 已登记，敲“切换只在失败时发通知”能查到。测完
        // 恢复原偏好。
        let previous = UserDefaults.standard.object(forKey: TurnNotificationPreference.failureOnlyKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: TurnNotificationPreference.failureOnlyKey)
            } else {
                UserDefaults.standard.removeObject(forKey: TurnNotificationPreference.failureOnlyKey)
            }
        }
        UserDefaults.standard.removeObject(forKey: TurnNotificationPreference.failureOnlyKey)
        try check(!TurnNotificationPreference.loadFailureOnly())
        try check(TurnNotificationPreference.toggleFailureOnly())
        try check(TurnNotificationPreference.loadFailureOnly())
        try check(!TurnNotificationPreference.toggleFailureOnly())
        try check(!TurnNotificationPreference.loadFailureOnly())
        try check(KeyboardShortcuts.all.contains { $0.id == "toggle-failure-only-notifications" && $0.keys == "⌘⇧Q" })
        try check(KeyboardShortcuts.filter(query: "切换只在失败时发通知").contains { $0.id == "toggle-failure-only-notifications" })
    }

    func exportConversationHTMLShortcut() throws {
        // ⌘⇧W 导出当前对话为 HTML：没选分支时请求不发；
        // 选了分支请求计数加一，对话视图看到就弹保存面板。
        // 快捷键已登记，敲“导出当前对话为 HTML”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.requestExportConversationHTML())
        try check(store.exportConversationHTMLRequest == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.requestExportConversationHTML())
        try check(store.exportConversationHTMLRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "export-conversation-html" && $0.keys == "⌘⇧W" })
        try check(KeyboardShortcuts.filter(query: "导出当前对话为 HTML").contains { $0.id == "export-conversation-html" })
    }

    func exportConversationPlainTextShortcut() throws {
        // ⌘⇧V 导出当前对话为纯文本：没选分支时请求不发；
        // 选了分支请求计数加一，对话视图看到就弹保存面板。
        // 快捷键已登记，敲“导出当前对话为纯文本”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.requestExportConversationPlainText())
        try check(store.exportConversationPlainTextRequest == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.requestExportConversationPlainText())
        try check(store.exportConversationPlainTextRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "export-conversation-plain-text" && $0.keys == "⌘⇧V" })
        try check(KeyboardShortcuts.filter(query: "导出当前对话为纯文本").contains { $0.id == "export-conversation-plain-text" })
    }

    func deleteCurrentRoleShortcut() throws {
        // ⌘⇧⌫ 删除当前分支：没建项目或当前是主业务时请求
        // 不发；切到开发分支后能请求，工作台看到就弹确认
        // 框，确认后走 deleteRole 真的删掉、选中切回主
        // 业务。快捷键已登记，敲“删除当前分支”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canDeleteCurrentRole)
        try check(!store.requestDeleteCurrentRole())
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        try check(!store.canDeleteCurrentRole)
        try check(!store.requestDeleteCurrentRole())
        try check(store.deleteCurrentRoleRequest == 0)
        store.selectRole(developer.id)
        try check(store.canDeleteCurrentRole)
        try check(store.requestDeleteCurrentRole())
        try check(store.deleteCurrentRoleRequest == 1)
        try check(store.deleteRole(developer.id))
        try check(store.project?.role(developer.id) == nil)
        try check(store.selectedRoleID == business.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "delete-current-role" && $0.keys == "⌘⇧⌫" })
        try check(KeyboardShortcuts.filter(query: "删除当前分支").contains { $0.id == "delete-current-role" })
    }

    func dayCollapseTogglesExceptToday() throws {
        // 按天折叠：旧的天点一下折起来，再点展开；今天不能折叠，正在进行
        // 的对话不能藏起来；同一天折两次回到展开。
        let calendar = Calendar.current
        let now = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        let yesterday = calendar.startOfDay(for: try require(calendar.date(byAdding: .day, value: -1, to: now)))
        let today = calendar.startOfDay(for: now)
        let collapsed = DayCollapse.toggle([], day: yesterday, now: now)
        try check(collapsed == [yesterday])
        try check(DayCollapse.toggle(collapsed, day: yesterday, now: now) == [])
        try check(DayCollapse.toggle([], day: today, now: now) == [])
        try check(DayCollapse.toggle(collapsed, day: today, now: now) == collapsed)
    }

    func dayCollapseCollapseAllExcludesToday() throws {
        // 一键折起全部旧日子：今天以外的天全折起来，今天不能折；
        // 只有今天时返回空，不折任何一天。
        let calendar = Calendar.current
        let now = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        let yesterday = calendar.startOfDay(for: try require(calendar.date(byAdding: .day, value: -1, to: now)))
        let twoDaysAgo = calendar.startOfDay(for: try require(calendar.date(byAdding: .day, value: -2, to: now)))
        let today = calendar.startOfDay(for: now)
        try check(DayCollapse.collapseAll([today, yesterday, twoDaysAgo], now: now) == [yesterday, twoDaysAgo])
        try check(DayCollapse.collapseAll([today], now: now).isEmpty)
        try check(DayCollapse.collapseAll([], now: now).isEmpty)
    }

    func dayCollapseExpandsJumpTargetDay() throws {
        // 跳转、搜索或未读分隔线指到折起来的那天时自动展开：那天本来就
        // 展开着、或消息不在列表里时不动。
        let calendar = Calendar.current
        let now = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        let yesterday = try require(calendar.date(byAdding: .day, value: -1, to: now))
        let first = RelayMessage(isUser: true, text: "昨天一", created: yesterday)
        let second = RelayMessage(isUser: true, text: "今天", created: now)
        let day = calendar.startOfDay(for: yesterday)
        let collapsed: Set<Date> = [day]
        try check(DayCollapse.expandDay(of: first.id, in: [first, second], collapsed: collapsed) == [])
        try check(DayCollapse.expandDay(of: second.id, in: [first, second], collapsed: collapsed) == collapsed)
        try check(DayCollapse.expandDay(of: UUID(), in: [first, second], collapsed: collapsed) == collapsed)
        try check(DayCollapse.expandDay(of: nil, in: [first, second], collapsed: collapsed) == collapsed)
        try check(DayCollapse.day(of: first.id, in: [first, second]) == day)
        try check(DayCollapse.day(of: UUID(), in: [first, second]) == nil)
    }

    func dayCollapsePersistsAcrossRestarts() throws {
        // 按天折叠重启后还在：折起来的天按分支记进 UserDefaults，读回来
        // 还是折着的；各分支的 key 不一样，互不干扰；清掉后读回来是空的。
        let roleID = UUID(), otherID = UUID()
        defer {
            UserDefaults.standard.removeObject(forKey: DayCollapse.key(for: roleID))
            UserDefaults.standard.removeObject(forKey: DayCollapse.key(for: otherID))
        }
        UserDefaults.standard.removeObject(forKey: DayCollapse.key(for: roleID))
        UserDefaults.standard.removeObject(forKey: DayCollapse.key(for: otherID))
        try check(DayCollapse.load(roleID: roleID).isEmpty)
        try check(DayCollapse.key(for: roleID) != DayCollapse.key(for: otherID))
        let calendar = Calendar.current
        let now = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        let yesterday = calendar.startOfDay(for: try require(calendar.date(byAdding: .day, value: -1, to: now)))
        let collapsed = DayCollapse.toggle([], day: yesterday, now: now)
        DayCollapse.save(collapsed, roleID: roleID)
        try check(DayCollapse.load(roleID: roleID) == [yesterday])
        try check(DayCollapse.load(roleID: otherID).isEmpty)
        DayCollapse.save([], roleID: roleID)
        try check(DayCollapse.load(roleID: roleID).isEmpty)
    }

    func selectRoleByNumberShortcut() throws {
        // ⌘⌥1–⌘⌥9 按序号切换分支：按侧边栏顺序（置顶在
        // 前、已归档不算）直接跳到第几支，序号超出或为负
        // 时什么都不做。快捷键已登记，敲“序号”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.selectRole(at: 0))
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        // 测试置顶后侧边栏顺序是测试、主业务、开发。
        store.togglePin(tester.id)
        try check(store.selectRole(at: 0))
        try check(store.selectedRoleID == tester.id)
        try check(store.selectRole(at: 2))
        try check(store.selectedRoleID == developer.id)
        try check(!store.selectRole(at: 3))
        try check(store.selectedRoleID == developer.id)
        try check(!store.selectRole(at: -1))
        // 开发归档后序号只算剩下的两支。
        store.archiveRole(developer.id)
        try check(store.selectRole(at: 1))
        try check(store.selectedRoleID == business.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "role-number" && $0.keys == "⌘⌥1 – ⌘⌥9" })
        try check(KeyboardShortcuts.filter(query: "序号").contains { $0.id == "role-number" })
    }

    func exportConversationJSONShortcut() throws {
        // ⌘⇧K 导出当前对话为 JSON：没选分支时请求不发；
        // 选了分支请求计数加一，对话视图看到就弹保存面板。
        // 快捷键已登记，敲“JSON”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.requestExportConversationJSON())
        try check(store.exportConversationJSONRequest == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.requestExportConversationJSON())
        try check(store.exportConversationJSONRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "export-conversation-json" && $0.keys == "⌘⇧K" })
        try check(KeyboardShortcuts.filter(query: "JSON").contains { $0.id == "export-conversation-json" })
    }

    func deleteCurrentProjectShortcut() async throws {
        // ⌘⌥⌫ 删除当前项目：没选项目时请求不发；项目里有
        // 分支正在执行时不能删、请求不发；空闲时请求计数
        // 加一，工作台看到就弹确认框。快捷键已登记，敲
        // “删除当前项目”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            try await Task.sleep(for: .milliseconds(500))
            return AgentReply(text: "好的。")
        }
        try check(!store.canDeleteCurrentProject)
        try check(!store.requestDeleteCurrentProject())
        store.addProject(name: "示例", directory: directory.path)
        try check(store.canDeleteCurrentProject)
        let business = try require(store.project?.business)
        try check(store.send("核对退款规则"))
        for _ in 0..<200 {
            if store.isRunning(business.id) { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.isRunning(business.id))
        try check(!store.canDeleteCurrentProject)
        try check(!store.requestDeleteCurrentProject())
        try check(store.deleteCurrentProjectRequest == 0)
        try await waitForTurns(store)
        try check(store.canDeleteCurrentProject)
        try check(store.requestDeleteCurrentProject())
        try check(store.deleteCurrentProjectRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "delete-current-project" && $0.keys == "⌘⌥⌫" })
        try check(KeyboardShortcuts.filter(query: "删除当前项目").contains { $0.id == "delete-current-project" })
    }

    func saveCurrentDraftAsTemplateShortcut() throws {
        // ⌘⇧G 把当前草稿存为常用口令：没草稿或只有引用块
        // 时不能存；存了草稿后标题取正文首行、引用块剥掉，
        // 存过同一句再按不能重复存。快捷键已登记，敲
        // “草稿”能查到。测完恢复原草稿。
        let original = UserDefaults.standard.dictionary(forKey: ComposerDrafts.defaultsKey)
        defer {
            if let original {
                UserDefaults.standard.set(original, forKey: ComposerDrafts.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: ComposerDrafts.defaultsKey)
            }
        }
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        ComposerDrafts.save([:])
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.role)
        try check(!store.canSaveCurrentDraftAsTemplate)
        try check(!store.saveCurrentDraftAsTemplate())
        ComposerDrafts.save([business.id: "> 上一句结论"])
        try check(!store.canSaveCurrentDraftAsTemplate)
        ComposerDrafts.save([business.id: "> 上一句结论\n先查第一阶段，再派单"])
        try check(store.canSaveCurrentDraftAsTemplate)
        try check(store.saveCurrentDraftAsTemplate())
        try check(store.data.promptTemplates.count == 1)
        try check(store.data.promptTemplates.first?.body == "先查第一阶段，再派单")
        try check(store.data.promptTemplates.first?.title == "先查第一阶段，再派单")
        try check(!store.canSaveCurrentDraftAsTemplate)
        try check(!store.saveCurrentDraftAsTemplate())
        try check(store.data.promptTemplates.count == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "save-current-draft-template" && $0.keys == "⌘⇧G" })
        try check(KeyboardShortcuts.filter(query: "草稿").contains { $0.id == "save-current-draft-template" })
    }

    func markAllProjectsReadShortcut() async throws {
        // ⌘⇧Y 全部项目全部标为已读：没有未读时菜单项
        // 禁用、按了什么都不做；两个项目各攒一条未读后
        // 一次全清掉，再按一次没有可清的。快捷键已登记，
        // 敲“全部项目”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let dirA = directory.appending(path: "a")
        let dirB = directory.appending(path: "b")
        try FileManager.default.createDirectory(at: dirA, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.totalUnreadCount == 0)
        try check(!store.markAllProjectsRead())
        store.addProject(name: "项目 A", directory: dirA.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲的口令"))
        try await waitForTurns(store)
        store.addProject(name: "项目 B", directory: dirB.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙的口令"))
        try await waitForTurns(store)
        store.selectProject(projectA.id)
        store.markUnread(businessA.id)
        store.selectProject(projectB.id)
        store.markUnread(businessB.id)
        try check(store.totalUnreadCount == 2)
        try check(store.currentProjectUnreadCount == 1)
        try check(store.markAllProjectsRead())
        try check(store.totalUnreadCount == 0)
        try check(!store.markAllProjectsRead())
        try check(KeyboardShortcuts.all.contains { $0.id == "mark-all-projects-read" && $0.keys == "⌘⇧Y" })
        try check(KeyboardShortcuts.filter(query: "全部项目").contains { $0.id == "mark-all-projects-read" })
    }

    func moveCurrentRoleShortcut() throws {
        // ⌘⇧↑ / ⌘⇧↓ 当前分支上移 / 下移：按侧边栏顺序在
        // 同组内挪一位，置顶组和非置顶组不串，已经在同组
        // 最前 / 最后时挪不动。快捷键已登记，敲“上移”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canMoveCurrentRole(offset: -1))
        try check(!store.moveCurrentRole(offset: 1))
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        // 主业务在最前，上移挪不动；下移后顺序是开发、主业务、测试。
        try check(store.selectedRoleID == business.id)
        try check(!store.canMoveCurrentRole(offset: -1))
        try check(!store.moveCurrentRole(offset: -1))
        try check(store.canMoveCurrentRole(offset: 1))
        try check(store.moveCurrentRole(offset: 1))
        try check(store.switchableRoles.map(\.id) == [developer.id, business.id, tester.id])
        // 再下移一位到最后，下移就挪不动了；上移能挪回来。
        try check(store.moveCurrentRole(offset: 1))
        try check(store.switchableRoles.map(\.id) == [developer.id, tester.id, business.id])
        try check(!store.canMoveCurrentRole(offset: 1))
        try check(store.moveCurrentRole(offset: -1))
        try check(store.switchableRoles.map(\.id) == [developer.id, business.id, tester.id])
        // 测试置顶后在置顶组只有它一支，上下都挪不动，
        // 不会因为挪一下掉进非置顶组。
        store.togglePin(tester.id)
        store.selectRole(tester.id)
        try check(store.switchableRoles.map(\.id) == [tester.id, developer.id, business.id])
        try check(!store.canMoveCurrentRole(offset: -1))
        try check(!store.canMoveCurrentRole(offset: 1))
        try check(!store.moveCurrentRole(offset: 1))
        try check(store.switchableRoles.map(\.id) == [tester.id, developer.id, business.id])
        // 非置顶组第一支上移也挪不动，不会串进置顶组。
        store.selectRole(developer.id)
        try check(!store.canMoveCurrentRole(offset: -1))
        try check(KeyboardShortcuts.all.contains { $0.id == "move-role-up" && $0.keys == "⌘⇧↑" })
        try check(KeyboardShortcuts.all.contains { $0.id == "move-role-down" && $0.keys == "⌘⇧↓" })
        try check(KeyboardShortcuts.filter(query: "上移").contains { $0.id == "move-role-up" })
    }

    func clearFinishedCardsShortcut() throws {
        // ⌘⌥Z 清理当前项目已完成的交接卡：一张已完成的
        // 都没有时请求不发；撤销一张后计数对得上、请求
        // 计数加一，确认后真的清掉、待确认的不动。快捷键
        // 已登记，敲“清理已完成”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.finishedCardCount == 0)
        try check(!store.requestClearFinishedCards())
        store.addProject(name: "示例", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        try check(store.finishedCardCount == 0)
        try check(!store.requestClearFinishedCards())
        try check(store.clearFinishedCardsRequest == 0)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "撤销的", brief: "做撤销的"))
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "待确认的", brief: "做待确认的"))
        let cards = try require(store.project).cards
        try check(cards.count == 2)
        store.cancelCard(cards[0].id)
        try check(store.finishedCardCount == 1)
        try check(store.requestClearFinishedCards())
        try check(store.clearFinishedCardsRequest == 1)
        try check(store.clearFinishedCards(in: project.id) == 1)
        try check(store.finishedCardCount == 0)
        try check(try require(store.project).cards.map(\.id) == [cards[1].id])
        try check(!store.requestClearFinishedCards())
        try check(KeyboardShortcuts.all.contains { $0.id == "clear-finished-cards" && $0.keys == "⌘⌥Z" })
        try check(KeyboardShortcuts.filter(query: "已完成的交接卡").contains { $0.id == "clear-finished-cards" })
    }

    func clearCurrentTurnHistoryShortcut() async throws {
        // ⌘⇧0 清空当前分支轮次记录：没跑过轮次时请求不
        // 发；跑完一轮后统计和最近记录都有，请求计数加一，
        // 确认后真的清掉、再按请求不发。快捷键已登记，敲
        // “轮次记录”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canClearCurrentTurnHistory)
        try check(!store.requestClearCurrentTurnHistory())
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.role)
        try check(!store.canClearCurrentTurnHistory)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        let afterTurn = try require(store.project?.role(business.id))
        try check(afterTurn.turnStats != nil)
        try check(!afterTurn.recentTurns.isEmpty)
        try check(store.canClearCurrentTurnHistory)
        try check(store.requestClearCurrentTurnHistory())
        try check(store.clearCurrentTurnHistoryRequest == 1)
        store.clearTurnHistory(for: business.id)
        let cleared = try require(store.project?.role(business.id))
        try check(cleared.turnStats == nil)
        try check(cleared.recentTurns.isEmpty)
        try check(!store.canClearCurrentTurnHistory)
        try check(!store.requestClearCurrentTurnHistory())
        try check(KeyboardShortcuts.all.contains { $0.id == "clear-turn-history" && $0.keys == "⌘⇧0" })
        try check(KeyboardShortcuts.filter(query: "轮次记录").contains { $0.id == "clear-turn-history" })
    }

    func sessionPickerShortcut() throws {
        // ⌘⌥/ 选择当前分支已有会话：没建项目时请求不发；
        // 建好后请求计数加一，选完直接落盘不用再点保存，
        // 绑的还是原来那个时什么都不做，解除绑定后会话
        // ID 清掉；已归档的分支不能打开。快捷键已登记，
        // 敲“已有会话”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canOpenSessionPicker)
        try check(!store.requestSessionPicker())
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.role)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        try check(store.canOpenSessionPicker)
        try check(store.requestSessionPicker())
        try check(store.showSessionPickerRequest == 1)
        let sessionID = "123e4567-e89b-12d3-a456-426614174000"
        try check(store.bindSession(sessionID, for: business.id))
        try check(store.project?.role(business.id)?.sessionID == sessionID)
        try check(!store.bindSession(sessionID, for: business.id))
        // 同一个会话不能再绑到另一支，saveRole 照常拦下。
        try check(!store.bindSession(sessionID, for: developer.id))
        try check(store.project?.role(developer.id)?.sessionID == nil)
        store.errorMessage = nil
        try check(store.bindSession(nil, for: business.id))
        try check(store.project?.role(business.id)?.sessionID == nil)
        try check(!store.bindSession(nil, for: business.id))
        // 开发归档后切过去，会话选择器打不开。
        try check(store.archiveRole(developer.id))
        store.selectRole(developer.id)
        try check(!store.canOpenSessionPicker)
        try check(!store.requestSessionPicker())
        try check(store.showSessionPickerRequest == 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "session-picker" && $0.keys == "⌘⌥/" })
        try check(KeyboardShortcuts.filter(query: "已有会话").contains { $0.id == "session-picker" })
    }

    func copyQueuedShortcut() async throws {
        // ⌘⌥; 复制全部排队消息：没建项目、或一条都没排时
        // 没有可复制的、菜单项禁用；第一轮跑着时排两句，
        // 文本一行一条、按发送顺序，跑完队列空了又没有
        // 可复制的。快捷键已登记，敲“排队消息”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            if await attempts.next() == 1 { try await Task.sleep(for: .milliseconds(300)) }
            return AgentReply(text: "已完成。")
        }
        try check(store.currentQueuedText == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentQueuedText == nil)
        try check(store.send("第一句"))
        try check(store.send("第二句先记下来"))
        try check(store.send("第三句也记下来"))
        try check(store.currentQueuedCount == 2)
        try check(store.currentQueuedText == "第二句先记下来\n第三句也记下来")
        try await waitForTurns(store)
        try check(store.currentQueuedCount == 0)
        try check(store.currentQueuedText == nil)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-queued" && $0.keys == "⌘⌥;" })
        try check(KeyboardShortcuts.filter(query: "排队消息").contains { $0.id == "copy-queued" })
    }

    func jumpAdjacentDayShortcut() async throws {
        // ⌘⇧[ / ⌘⇧] 按天跳转：不到两天时没有落点、菜单
        // 禁用；跨三天时下一天从第一天算起一条一条往后、
        // 最后一天绕回第一天，上一天从最后一天算起往前退、
        // 第一天之前绕回最后一天。快捷键已登记，敲“上一天”
        // 和“下一天”能查到。
        let calendar = Calendar.current
        let now = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        let day1 = try require(calendar.date(byAdding: .day, value: -2, to: now))
        let day2 = try require(calendar.date(byAdding: .day, value: -1, to: now))
        let first = RelayMessage(isUser: true, text: "前天一", created: day1)
        let firstAgain = RelayMessage(isUser: false, text: "前天二", created: day1.addingTimeInterval(60))
        let second = RelayMessage(isUser: true, text: "昨天", created: day2)
        let third = RelayMessage(isUser: true, text: "今天", created: now)
        let messages = [first, firstAgain, second, third]
        try check(MessageDays.adjacentDayMessageID(in: [], after: nil, step: 1) == nil)
        try check(MessageDays.adjacentDayMessageID(in: [third], after: nil, step: 1) == nil)
        try check(MessageDays.adjacentDayMessageID(in: messages, after: nil, step: 1) == first.id)
        try check(MessageDays.adjacentDayMessageID(in: messages, after: first.id, step: 1) == second.id)
        try check(MessageDays.adjacentDayMessageID(in: messages, after: second.id, step: 1) == third.id)
        try check(MessageDays.adjacentDayMessageID(in: messages, after: third.id, step: 1) == first.id)
        try check(MessageDays.adjacentDayMessageID(in: messages, after: nil, step: -1) == third.id)
        try check(MessageDays.adjacentDayMessageID(in: messages, after: third.id, step: -1) == second.id)
        try check(MessageDays.adjacentDayMessageID(in: messages, after: second.id, step: -1) == first.id)
        try check(MessageDays.adjacentDayMessageID(in: messages, after: first.id, step: -1) == third.id)
        // 落点在那天中间的消息上时，下一天跳到再下一天，
        // 不会跳回同一天的第一条。
        try check(MessageDays.adjacentDayMessageID(in: messages, after: firstAgain.id, step: 1) == second.id)
        // store 层：没建项目、或只有今天的消息时不能跳。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canJumpToAdjacentDay)
        try check(!store.jumpToNextDay())
        try check(!store.jumpToPreviousDay())
        store.addProject(name: "示例", directory: directory.path)
        try check(store.send("今天的第一句"))
        try await waitForTurns(store)
        try check(!store.canJumpToAdjacentDay)
        try check(!store.jumpToNextDay())
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-day" && $0.keys == "⌘⇧[" })
        try check(KeyboardShortcuts.all.contains { $0.id == "next-day" && $0.keys == "⌘⇧]" })
        try check(KeyboardShortcuts.filter(query: "上一天").contains { $0.id == "prev-day" })
        try check(KeyboardShortcuts.filter(query: "下一天").contains { $0.id == "next-day" })
    }

    func copyRoleOverviewShortcut() async throws {
        // ⌘⌥' 复制当前分支对话概览：没建项目、或一条消息
        // 都没有时没有可复制的、菜单项禁用；发过一轮后
        // 给出的就是分支设置里同一份概览文案。快捷键已
        // 登记，敲“对话概览”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleOverviewText == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleOverviewText == nil)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.currentRoleOverviewText == "2 条消息 · 0 个附件")
        let role = try require(store.role)
        try check(store.currentRoleOverviewText == RoleOverview.summary(for: role))
        // 切到没消息的开发分支，又没有可复制的。
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.currentRoleOverviewText == nil)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-overview" && $0.keys == "⌘⌥'" })
        try check(KeyboardShortcuts.filter(query: "对话概览").contains { $0.id == "copy-role-overview" })
    }

    func resetPaneWidthsShortcut() throws {
        // ⌘⌥= 重置面板宽度：两个面板都是默认宽时请求不
        // 发；拖宽任意一个后能重置，重置后两个都回默认、
        // 请求计数加一，再按又请求不发。快捷键已登记，
        // 敲“重置”能查到。测完把原来的宽度偏好放回去。
        let previousSidebar = UserDefaults.standard.object(forKey: SidebarWidth.defaultsKey)
        let previousHandoff = UserDefaults.standard.object(forKey: HandoffPaneWidth.defaultsKey)
        defer {
            if let previousSidebar {
                UserDefaults.standard.set(previousSidebar, forKey: SidebarWidth.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: SidebarWidth.defaultsKey)
            }
            if let previousHandoff {
                UserDefaults.standard.set(previousHandoff, forKey: HandoffPaneWidth.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: HandoffPaneWidth.defaultsKey)
            }
        }
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        SidebarWidth.save(SidebarWidth.default)
        HandoffPaneWidth.save(HandoffPaneWidth.default)
        try check(!store.canResetPaneWidths)
        try check(!store.requestResetPaneWidths())
        try check(store.resetPaneWidthsRequest == 0)
        SidebarWidth.save(280)
        try check(store.canResetPaneWidths)
        try check(store.requestResetPaneWidths())
        try check(store.resetPaneWidthsRequest == 1)
        try check(SidebarWidth.load() == SidebarWidth.default)
        try check(HandoffPaneWidth.load() == HandoffPaneWidth.default)
        try check(!store.canResetPaneWidths)
        HandoffPaneWidth.save(400)
        try check(store.canResetPaneWidths)
        try check(store.requestResetPaneWidths())
        try check(HandoffPaneWidth.load() == HandoffPaneWidth.default)
        try check(!store.requestResetPaneWidths())
        try check(KeyboardShortcuts.all.contains { $0.id == "reset-pane-widths" && $0.keys == "⌘⌥=" })
        try check(KeyboardShortcuts.filter(query: "重置").contains { $0.id == "reset-pane-widths" })
    }

    func unbindCurrentSessionShortcut() throws {
        // ⌘⌥\\ 解除当前分支会话绑定：没建项目、或没绑
        // 会话时不能解、菜单项禁用；绑上后能解，解完
        // 会话 ID 清掉，再解又不能。快捷键已登记，敲
        // “解除”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canUnbindCurrentSession)
        try check(!store.unbindCurrentSession())
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.role)
        try check(!store.canUnbindCurrentSession)
        try check(!store.unbindCurrentSession())
        let sessionID = "123e4567-e89b-12d3-a456-426614174000"
        try check(store.bindSession(sessionID, for: business.id))
        try check(store.canUnbindCurrentSession)
        try check(store.unbindCurrentSession())
        try check(store.project?.role(business.id)?.sessionID == nil)
        try check(!store.canUnbindCurrentSession)
        try check(!store.unbindCurrentSession())
        try check(KeyboardShortcuts.all.contains { $0.id == "unbind-session" && $0.keys == "⌘⌥\\" })
        try check(KeyboardShortcuts.filter(query: "解除").contains { $0.id == "unbind-session" })
    }

    func exportRoleConfigShortcut() throws {
        // ⌘⌥` 导出当前分支配置：没建项目时请求不发、菜单
        // 项禁用；有当前分支时请求计数加一，工作台据此弹
        // 保存面板。快捷键已登记，敲“导出当前分支配置”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.requestExportCurrentRoleConfig())
        try check(store.exportRoleConfigRequest == 0)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.requestExportCurrentRoleConfig())
        try check(store.exportRoleConfigRequest == 1)
        try check(store.requestExportCurrentRoleConfig())
        try check(store.exportRoleConfigRequest == 2)
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-config" && $0.keys == "⌘⌥`" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支配置").contains { $0.id == "export-role-config" })
    }

    func jumpDraftShortcut() throws {
        // ⌘⇧. / ⌘⇧, 上下跳有草稿的分支：没草稿时没有
        // 落点、菜单项禁用；两个项目各有一支留了草稿
        // 时，下一个跨项目绕过去、上一个退回来，只有空
        // 白不算草稿，当前这支有草稿也不原地打转。快捷
        // 键已登记，敲“有草稿”能查到。测完恢复原草稿。
        let original = UserDefaults.standard.dictionary(forKey: ComposerDrafts.defaultsKey)
        defer {
            if let original {
                UserDefaults.standard.set(original, forKey: ComposerDrafts.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: ComposerDrafts.defaultsKey)
            }
        }
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        ComposerDrafts.save([:])
        try check(store.nextDraftTarget == nil)
        try check(!store.jumpToNextDraft())
        try check(!store.jumpToPreviousDraft())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        // 只有空白不算草稿。
        ComposerDrafts.save([developerA.id: "   "])
        store.select(projectID: projectA.id, roleID: businessA.id)
        try check(store.nextDraftTarget == nil)
        ComposerDrafts.save([developerA.id: "甲的半句口令", testerB.id: "乙的半句口令"])
        // 当前在甲的主业务，下一个是甲的开发。
        try check(store.jumpToNextDraft())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        // 再下一个跨项目到乙的测试。
        try check(store.jumpToNextDraft())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == testerB.id)
        // 上一个退回甲的开发。
        try check(store.jumpToPreviousDraft())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        ComposerDrafts.save([:])
        try check(store.nextDraftTarget == nil)
        try check(!store.jumpToNextDraft())
        try check(KeyboardShortcuts.all.contains { $0.id == "next-draft" && $0.keys == "⌘⇧." })
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-draft" && $0.keys == "⌘⇧," })
        try check(KeyboardShortcuts.filter(query: "有草稿").contains { $0.id == "next-draft" })
        try check(KeyboardShortcuts.filter(query: "有草稿").contains { $0.id == "prev-draft" })
    }

    func copyAllPendingShortcut() throws {
        // ⌘⌥⇧' 复制全部项目待确认清单：没有待确认卡
        // 时没有可复制的、菜单项禁用；两个项目各有一
        // 张时给出的清单两张都在，和待处理总览复制同
        // 一份 Markdown。快捷键已登记，敲“全部项目待
        // 确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allPendingMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allPendingMarkdown == nil)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲的登录", brief: "实现登录表单"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙的退款", brief: "核对退款规则"))
        try check(store.pendingCardTotal == 2)
        let markdown = try require(store.allPendingMarkdown)
        try check(markdown.contains("甲的登录"))
        try check(markdown.contains("乙的退款"))
        try check(markdown.contains("实现登录表单"))
        try check(markdown.contains("核对退款规则"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-pending" && $0.keys == "⌘⌥⇧'" })
        try check(KeyboardShortcuts.filter(query: "全部项目待确认").contains { $0.id == "copy-all-pending" })
    }

    func jumpCancelledShortcut() async throws {
        // ⌘⇧= / ⌘⇧- 上下跳已中止的消息：下一条只认已
        // 中止的、跑完的跳过，最后一条绕回第一条；上一
        // 条从最后一条算起往前退、第一条之前绕回最后一
        // 条。store 层没建项目、或没有已中止消息时不能
        // 跳、菜单项禁用。快捷键已登记，敲“已中止”能
        // 查到。
        let first = RelayMessage(isUser: false, text: "第一次停了", cancelled: true)
        let done = RelayMessage(isUser: false, text: "这次跑完了")
        let second = RelayMessage(isUser: false, text: "第二次停了", cancelled: true)
        let messages = [first, done, second]
        try check(MessageJump.next(in: messages, after: nil, where: \.cancelled) == first.id)
        try check(MessageJump.next(in: messages, after: first.id, where: \.cancelled) == second.id)
        try check(MessageJump.next(in: messages, after: second.id, where: \.cancelled) == first.id)
        try check(MessageJump.previous(in: messages, before: nil, where: \.cancelled) == second.id)
        try check(MessageJump.previous(in: messages, before: second.id, where: \.cancelled) == first.id)
        try check(MessageJump.previous(in: messages, before: first.id, where: \.cancelled) == second.id)
        try check(MessageJump.next(in: [done], after: nil, where: \.cancelled) == nil)
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canJumpToNextCancelled)
        try check(!store.jumpToNextCancelled())
        try check(!store.jumpToPreviousCancelled())
        store.addProject(name: "示例", directory: directory.path)
        try check(store.send("今天的第一句"))
        try await waitForTurns(store)
        try check(!store.canJumpToNextCancelled)
        try check(!store.jumpToNextCancelled())
        try check(KeyboardShortcuts.all.contains { $0.id == "next-cancelled" && $0.keys == "⌘⇧=" })
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-cancelled" && $0.keys == "⌘⇧-" })
        try check(KeyboardShortcuts.filter(query: "已中止").contains { $0.id == "next-cancelled" })
        try check(KeyboardShortcuts.filter(query: "已中止").contains { $0.id == "prev-cancelled" })
    }

    func copyTurnStatsShortcut() async throws {
        // ⌘⌥⇧= 复制当前分支轮次耗时：没建项目、或还
        // 没跑完过一轮时没有可复制的、菜单项禁用；跑
        // 完一轮后给出的就是分支设置里同一份耗时文
        // 案。快捷键已登记，敲“轮次耗时”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleTurnStatsText == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleTurnStatsText == nil)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        let text = try require(store.currentRoleTurnStatsText)
        try check(text.contains("1 轮"))
        let role = try require(store.role)
        try check(text == role.turnStats?.summary)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-turn-stats" && $0.keys == "⌘⌥⇧=" })
        try check(KeyboardShortcuts.filter(query: "轮次耗时").contains { $0.id == "copy-turn-stats" })
    }

    func copyRecentTurnsShortcut() async throws {
        // ⌘⌥⇧- 复制全部最近轮次记录：没建项目、或一
        // 条记录都没有时没有可复制的、菜单项禁用；跑
        // 完一轮后给出的就是分支设置“复制全部”同一
        // 份文案，条数对得上。快捷键已登记，敲“最近
        // 轮次记录”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleRecentTurnCount == 0)
        try check(store.currentRoleRecentTurnsText == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleRecentTurnsText == nil)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.currentRoleRecentTurnCount == 1)
        let text = try require(store.currentRoleRecentTurnsText)
        try check(text.contains("成功"))
        let role = try require(store.role)
        try check(text == TurnLog.text(role.recentTurns))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-recent-turns" && $0.keys == "⌘⌥⇧-" })
        try check(KeyboardShortcuts.filter(query: "最近轮次记录").contains { $0.id == "copy-recent-turns" })
    }

    func exportRecentTurnsShortcut() async throws {
        // ⌃⌘T 导出当前分支最近轮次记录为 Markdown 文
        // 件：一条记录都没有时没有可导的、菜单项禁
        // 用；跑完一轮后导出的就是复制全部最近轮次记
        // 录同一份文本，默认文件名带日期。快捷键已登
        // 记，敲“导出当前分支最近轮次”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleRecentTurnCount == 0)
        try check(store.currentRoleRecentTurnsText == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleRecentTurnsText == nil)
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.currentRoleRecentTurnCount == 1)
        let text = try require(store.currentRoleRecentTurnsText)
        try check(text.contains("成功"))
        let role = try require(store.role)
        try check(text == TurnLog.text(role.recentTurns))
        try check(ConversationExport.filename(base: "最近轮次", fileExtension: "md")
            .hasPrefix("最近轮次-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-recent-turns" && $0.keys == "⌃⌘T" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支最近轮次").contains { $0.id == "export-recent-turns" })
    }

    func copyProjectRecentTurnsShortcut() async throws {
        // ⌃⌘R 复制当前项目最近轮次记录：一条记录都
        // 没有时没有可复制的、菜单项禁用；主业务和开
        // 发各跑一轮、测试没跑时，一支一段、没记录的
        // 支不成段，每段带分支名标题和结果。快捷键已
        // 登记，敲“复制当前项目最近轮次”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectRecentTurnCount == 0)
        try check(store.currentProjectRecentTurnsText == nil)
        let project = try require(store.project)
        let developer = try require(project.roles.first { $0.kind == .developer })
        try check(store.send("主业务先跑一轮"))
        try await waitForTurns(store)
        store.selectRole(developer.id)
        try check(store.send("开发再跑一轮"))
        try await waitForTurns(store)
        try check(store.currentProjectRecentTurnCount == 2)
        let text = try require(store.currentProjectRecentTurnsText)
        try check(text.contains("# 主业务 — 最近轮次记录"))
        try check(text.contains("# 开发 — 最近轮次记录"))
        try check(!text.contains("# 测试 — 最近轮次记录"))
        try check(text.contains("成功"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-recent-turns" && $0.keys == "⌃⌘R" })
        try check(KeyboardShortcuts.filter(query: "复制当前项目最近轮次").contains { $0.id == "copy-project-recent-turns" })
    }

    func exportProjectRecentTurnsShortcut() async throws {
        // ⌃⌘⇧R 导出当前项目最近轮次记录为 Markdown
        // 文件：一条记录都没有时没有可导的、菜单项
        // 禁用；主业务和开发各跑一轮、测试没跑时，
        // 导出的就是复制当前项目最近轮次记录同一份
        // 文本，一支一段、没记录的支不成段，默认文
        // 件名带日期。快捷键已登记，敲“导出当前项目
        // 最近轮次”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectRecentTurnsText == nil)
        let project = try require(store.project)
        let developer = try require(project.roles.first { $0.kind == .developer })
        try check(store.send("主业务先跑一轮"))
        try await waitForTurns(store)
        store.selectRole(developer.id)
        try check(store.send("开发再跑一轮"))
        try await waitForTurns(store)
        try check(store.currentProjectRecentTurnCount == 2)
        let text = try require(store.currentProjectRecentTurnsText)
        try check(text.contains("# 主业务 — 最近轮次记录"))
        try check(text.contains("# 开发 — 最近轮次记录"))
        try check(!text.contains("# 测试 — 最近轮次记录"))
        try check(ConversationExport.filename(base: "最近轮次", fileExtension: "md")
            .hasPrefix("最近轮次-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-recent-turns" && $0.keys == "⌃⌘⇧R" })
        try check(KeyboardShortcuts.filter(query: "导出当前项目最近轮次").contains { $0.id == "export-project-recent-turns" })
    }

    func copyAllRecentTurnsShortcut() async throws {
        // ⌃⌘L 复制全部项目最近轮次记录：一条记录都
        // 没有时没有可复制的、菜单项禁用；两个项目
        // 各跑一轮、第三个没跑时，一个项目一段、两
        // 段都在，没记录的项目不成段。快捷键已登
        // 记，敲“复制全部项目最近轮次”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        let third = directory.appending(path: "third")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: third, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allProjectsRecentTurnCount == 0)
        try check(store.allProjectsRecentTurnsText == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allProjectsRecentTurnsText == nil)
        try check(store.send("甲跑一轮"))
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        try check(store.send("乙跑一轮"))
        try await waitForTurns(store)
        store.addProject(name: "丙", directory: third.path)
        try check(store.allProjectsRecentTurnCount == 2)
        let text = try require(store.allProjectsRecentTurnsText)
        try check(text.contains("# 甲 — 最近轮次记录"))
        try check(text.contains("# 乙 — 最近轮次记录"))
        try check(!text.contains("# 丙 — 最近轮次记录"))
        try check(text.contains("## 主业务"))
        try check(!text.contains("## 开发"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-recent-turns" && $0.keys == "⌃⌘L" })
        try check(KeyboardShortcuts.filter(query: "复制全部项目最近轮次").contains { $0.id == "copy-all-recent-turns" })
    }

    func exportAllRecentTurnsShortcut() async throws {
        // ⌃⌘⇧L 导出全部项目最近轮次记录为 Markdown
        // 文件：一条记录都没有时没有可导的、菜单项
        // 禁用；两个项目各跑一轮、第三个没跑时，导
        // 出的就是复制全部项目最近轮次记录同一份文
        // 本，一个项目一段、没记录的项目不成段，默
        // 认文件名带日期。快捷键已登记，敲“导出全部
        // 项目最近轮次”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        let third = directory.appending(path: "third")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: third, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allProjectsRecentTurnsText == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.send("甲跑一轮"))
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        try check(store.send("乙跑一轮"))
        try await waitForTurns(store)
        store.addProject(name: "丙", directory: third.path)
        try check(store.allProjectsRecentTurnCount == 2)
        let text = try require(store.allProjectsRecentTurnsText)
        try check(text.contains("# 甲 — 最近轮次记录"))
        try check(text.contains("# 乙 — 最近轮次记录"))
        try check(!text.contains("# 丙 — 最近轮次记录"))
        try check(ConversationExport.filename(base: "最近轮次", fileExtension: "md")
            .hasPrefix("最近轮次-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-recent-turns" && $0.keys == "⌃⌘⇧L" })
        try check(KeyboardShortcuts.filter(query: "导出全部项目最近轮次").contains { $0.id == "export-all-recent-turns" })
    }

    func copyProjectTurnStatsShortcut() async throws {
        // ⌃⌘W 复制当前项目轮次耗时：一支都没跑完过
        // 一轮时没有可复制的、菜单项禁用；主业务和
        // 开发各跑一轮、测试没跑时，一支一行、没跑
        // 过的支不写，每行带分支名和轮数。快捷键已
        // 登记，敲“复制当前项目轮次耗时”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectTurnStatsText == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectTurnStatsText == nil)
        let project = try require(store.project)
        let developer = try require(project.roles.first { $0.kind == .developer })
        try check(store.send("主业务先跑一轮"))
        try await waitForTurns(store)
        store.selectRole(developer.id)
        try check(store.send("开发再跑一轮"))
        try await waitForTurns(store)
        let text = try require(store.currentProjectTurnStatsText)
        try check(text.contains("主业务：本会话 1 轮"))
        try check(text.contains("开发：本会话 1 轮"))
        try check(!text.contains("测试："))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-turn-stats" && $0.keys == "⌃⌘W" })
        try check(KeyboardShortcuts.filter(query: "复制当前项目轮次耗时").contains { $0.id == "copy-project-turn-stats" })
    }

    func exportProjectTurnStatsShortcut() async throws {
        // ⌃⌘⇧W 导出当前项目轮次耗时为 Markdown 文
        // 件：一支都没跑完过一轮时没有可导的、菜单项
        // 禁用；跑完一轮后导出的就是复制当前项目轮次
        // 耗时同一份文本，默认文件名带日期。快捷键已
        // 登记，敲“导出当前项目轮次耗时”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectTurnStatsText == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectTurnStatsText == nil)
        try check(store.send("先跑一轮"))
        try await waitForTurns(store)
        let text = try require(store.currentProjectTurnStatsText)
        try check(text.contains("主业务：本会话 1 轮"))
        try check(ConversationExport.filename(base: "轮次耗时", fileExtension: "md")
            .hasPrefix("轮次耗时-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-turn-stats" && $0.keys == "⌃⌘⇧W" })
        try check(KeyboardShortcuts.filter(query: "导出当前项目轮次耗时").contains { $0.id == "export-project-turn-stats" })
    }

    func copyAllTurnStatsShortcut() async throws {
        // ⌃⌘Y 复制全部项目轮次耗时：一支都没跑完过一
        // 轮时没有可复制的、菜单项禁用；甲乙各跑一
        // 轮、丙没跑时，一个项目一段、没跑过的项目不
        // 成段，计数是跑过的分支数。快捷键已登记，敲
        // “复制全部项目轮次耗时”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let third = directory.appending(path: "third")
        try FileManager.default.createDirectory(at: third, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allProjectsTurnStatsCount == 0)
        try check(store.allProjectsTurnStatsText == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allProjectsTurnStatsText == nil)
        try check(store.send("甲跑一轮"))
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        try check(store.send("乙跑一轮"))
        try await waitForTurns(store)
        store.addProject(name: "丙", directory: third.path)
        try check(store.allProjectsTurnStatsCount == 2)
        let text = try require(store.allProjectsTurnStatsText)
        try check(text.contains("# 甲 — 轮次耗时"))
        try check(text.contains("# 乙 — 轮次耗时"))
        try check(!text.contains("# 丙 — 轮次耗时"))
        try check(text.contains("主业务：本会话 1 轮"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-turn-stats" && $0.keys == "⌃⌘Y" })
        try check(KeyboardShortcuts.filter(query: "复制全部项目轮次耗时").contains { $0.id == "copy-all-turn-stats" })
    }

    func exportAllTurnStatsShortcut() async throws {
        // ⌃⌘⇧Y 导出全部项目轮次耗时为 Markdown 文
        // 件：一支都没跑完过一轮时没有可导的、菜单项
        // 禁用；两个项目各跑一轮后导出的就是复制全部
        // 项目轮次耗时同一份文本，默认文件名带日期。
        // 快捷键已登记，敲“导出全部项目轮次耗时”能
        // 查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allProjectsTurnStatsText == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allProjectsTurnStatsText == nil)
        try check(store.send("甲跑一轮"))
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        try check(store.send("乙跑一轮"))
        try await waitForTurns(store)
        let text = try require(store.allProjectsTurnStatsText)
        try check(text.contains("# 甲 — 轮次耗时"))
        try check(text.contains("# 乙 — 轮次耗时"))
        try check(ConversationExport.filename(base: "轮次耗时", fileExtension: "md")
            .hasPrefix("轮次耗时-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-turn-stats" && $0.keys == "⌃⌘⇧Y" })
        try check(KeyboardShortcuts.filter(query: "导出全部项目轮次耗时").contains { $0.id == "export-all-turn-stats" })
    }

    func copyAllAttachmentsShortcut() async throws {
        // ⌃⌘B 复制全部项目附件清单：一个附件都没有时
        // 没有可复制的、菜单项禁用；甲乙各发一个附
        // 件、丙没发时，一个项目一段、没附件的项目不
        // 成段，计数是全部附件数。快捷键已登记，敲
        // “复制全部项目附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let third = directory.appending(path: "third")
        try FileManager.default.createDirectory(at: third, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allProjectsAttachmentCount == 0)
        try check(store.allProjectsAttachmentsMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allProjectsAttachmentsMarkdown == nil)
        let businessA = try require(store.role?.id)
        try store.addAttachment(to: businessA) {
            try AttachmentDraft(name: "登录页.png", data: Data("png".utf8))
        }
        try check(store.send("看这张登录页"))
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        let businessB = try require(store.role?.id)
        try store.addAttachment(to: businessB) {
            try AttachmentDraft(name: "崩溃日志.txt", data: Data("log".utf8))
        }
        try check(store.send("看这份崩溃日志"))
        try await waitForTurns(store)
        store.addProject(name: "丙", directory: third.path)
        try check(store.allProjectsAttachmentCount == 2)
        let markdown = try require(store.allProjectsAttachmentsMarkdown)
        try check(markdown.contains("# 甲 — 附件清单"))
        try check(markdown.contains("# 乙 — 附件清单"))
        try check(!markdown.contains("# 丙 — 附件清单"))
        try check(markdown.contains("登录页.png"))
        try check(markdown.contains("崩溃日志.txt"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-attachments" && $0.keys == "⌃⌘B" })
        try check(KeyboardShortcuts.filter(query: "复制全部项目附件").contains { $0.id == "copy-all-attachments" })
    }

    func exportAllAttachmentsShortcut() async throws {
        // ⌃⌘⇧B 导出全部项目附件清单为 Markdown 文
        // 件：一个附件都没有时没有可导的、菜单项禁
        // 用；两个项目各发一个附件后导出的就是复制全
        // 部项目附件清单同一份 Markdown，默认文件名带
        // 日期。快捷键已登记，敲“导出全部项目附件”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allProjectsAttachmentsMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allProjectsAttachmentsMarkdown == nil)
        let businessA = try require(store.role?.id)
        try store.addAttachment(to: businessA) {
            try AttachmentDraft(name: "登录页.png", data: Data("png".utf8))
        }
        try check(store.send("看这张登录页"))
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        let businessB = try require(store.role?.id)
        try store.addAttachment(to: businessB) {
            try AttachmentDraft(name: "崩溃日志.txt", data: Data("log".utf8))
        }
        try check(store.send("看这份崩溃日志"))
        try await waitForTurns(store)
        let markdown = try require(store.allProjectsAttachmentsMarkdown)
        try check(markdown.contains("# 甲 — 附件清单"))
        try check(markdown.contains("# 乙 — 附件清单"))
        try check(markdown.contains("登录页.png"))
        try check(markdown.contains("崩溃日志.txt"))
        try check(ConversationExport.filename(base: "附件清单", fileExtension: "md")
            .hasPrefix("附件清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-attachments" && $0.keys == "⌃⌘⇧B" })
        try check(KeyboardShortcuts.filter(query: "导出全部项目附件").contains { $0.id == "export-all-attachments" })
    }

    func exportProjectOverviewShortcut() throws {
        // ⌃⌘⇧O 导出当前项目概览为 Markdown 文件：
        // 没有项目时没有可导的、菜单项禁用；加了项目
        // 后导出的就是复制当前项目概览同一份文本，带
        // 分支数和消息数，默认文件名带日期。快捷键已
        // 登记，敲“导出当前项目概览”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectOverviewText == nil)
        store.addProject(name: "示例", directory: directory.path)
        let text = try require(store.currentProjectOverviewText)
        try check(text.contains("条消息"))
        try check(text.contains("分支"))
        try check(ConversationExport.filename(base: "项目概览", fileExtension: "md")
            .hasPrefix("项目概览-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-overview" && $0.keys == "⌃⌘⇧O" })
        try check(KeyboardShortcuts.filter(query: "导出当前项目概览").contains { $0.id == "export-project-overview" })
    }

    func copyAllStarredShortcut() async throws {
        // ⌘⇧; 复制全部收藏清单：没有收藏时没有可复制
        // 的、菜单项禁用；两个项目各收藏一条时给出的
        // 清单两条都在，和收藏一览复制同一份 Markdown。
        // 快捷键已登记，敲“全部收藏”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "结论在这里。")
        }
        try check(store.starredTotalCount == 0)
        try check(store.allStarredMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allStarredMarkdown == nil)
        try check(store.send("甲的问题"))
        try await waitForTurns(store)
        let replyA = try require(store.role?.messages.last)
        let roleA = try require(store.role)
        store.toggleStarred(messageID: replyA.id, for: roleA.id)
        try check(store.starredTotalCount == 1)
        store.addProject(name: "乙", directory: other.path)
        try check(store.send("乙的问题"))
        try await waitForTurns(store)
        let replyB = try require(store.role?.messages.last)
        let roleB = try require(store.role)
        store.toggleStarred(messageID: replyB.id, for: roleB.id)
        try check(store.starredTotalCount == 2)
        let markdown = try require(store.allStarredMarkdown)
        try check(markdown.contains("共 2 条收藏"))
        try check(markdown.contains("甲"))
        try check(markdown.contains("乙"))
        try check(markdown.contains("结论在这里。"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-starred" && $0.keys == "⌘⇧;" })
        try check(KeyboardShortcuts.filter(query: "全部收藏").contains { $0.id == "copy-all-starred" })
    }

    func copyProjectStarredShortcut() async throws {
        // ⌘⌥⇧5 复制本项目收藏清单：没建项目、或本项
        // 目没有收藏时没有可复制的、菜单项禁用；两个
        // 项目各收藏一条时给出的清单只含当前项目那
        // 条，别项目的收藏不混进来。快捷键已登记，敲
        // “本项目收藏”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, prompt, _, _ in
            AgentReply(text: prompt.contains("甲") ? "甲的结论。" : "乙的结论。")
        }
        try check(store.currentProjectStarredCount == 0)
        try check(store.currentProjectStarredMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.currentProjectStarredMarkdown == nil)
        try check(store.send("甲的问题"))
        try await waitForTurns(store)
        let replyA = try require(store.role?.messages.last)
        let roleA = try require(store.role)
        store.toggleStarred(messageID: replyA.id, for: roleA.id)
        try check(store.currentProjectStarredCount == 1)
        store.addProject(name: "乙", directory: other.path)
        try check(store.currentProjectStarredCount == 0)
        try check(store.currentProjectStarredMarkdown == nil)
        try check(store.send("乙的问题"))
        try await waitForTurns(store)
        let replyB = try require(store.role?.messages.last)
        let roleB = try require(store.role)
        store.toggleStarred(messageID: replyB.id, for: roleB.id)
        try check(store.currentProjectStarredCount == 1)
        let markdown = try require(store.currentProjectStarredMarkdown)
        try check(markdown.contains("共 1 条收藏"))
        try check(markdown.contains("乙的结论。"))
        try check(!markdown.contains("甲的结论。"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-starred" && $0.keys == "⌘⌥⇧5" })
        try check(KeyboardShortcuts.filter(query: "本项目收藏").contains { $0.id == "copy-project-starred" })
    }

    func exportProjectStarredShortcut() async throws {
        // ⌘⌥⇧6 导出本项目收藏清单为 Markdown 文件：
        // 本项目没有收藏时没有可导的、菜单项禁用；收
        // 藏一条后导出的就是复制本项目清单同一份
        // Markdown，别项目的收藏不混进来。快捷键已
        // 登记，敲“导出本项目收藏”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, prompt, _, _ in
            AgentReply(text: prompt.contains("甲") ? "甲的结论。" : "乙的结论。")
        }
        store.addProject(name: "甲", directory: directory.path)
        try check(store.send("甲的问题"))
        try await waitForTurns(store)
        let replyA = try require(store.role?.messages.last)
        let roleA = try require(store.role)
        store.toggleStarred(messageID: replyA.id, for: roleA.id)
        store.addProject(name: "乙", directory: other.path)
        try check(store.currentProjectStarredMarkdown == nil)
        try check(store.send("乙的问题"))
        try await waitForTurns(store)
        let replyB = try require(store.role?.messages.last)
        let roleB = try require(store.role)
        store.toggleStarred(messageID: replyB.id, for: roleB.id)
        let markdown = try require(store.currentProjectStarredMarkdown)
        try check(markdown.contains("共 1 条收藏"))
        try check(markdown.contains("乙的结论。"))
        try check(!markdown.contains("甲的结论。"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-starred" && $0.keys == "⌘⌥⇧6" })
        try check(KeyboardShortcuts.filter(query: "导出本项目收藏").contains { $0.id == "export-project-starred" })
    }

    func copyRoleStarredShortcut() async throws {
        // ⌘⌥⇧7 复制当前分支收藏清单：没建项目、或这
        // 一支没有收藏时没有可复制的、菜单项禁用；主
        // 业务和开发各收藏一条时，站在开发这支给出的
        // 清单只含开发那条。快捷键已登记，敲“当前分
        // 支收藏”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { role, _, _, _, _ in
            AgentReply(text: role.kind == .developer ? "开发的结论。" : "主业务的结论。")
        }
        try check(store.currentRoleStarredCount == 0)
        try check(store.currentRoleStarredMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleStarredMarkdown == nil)
        try check(store.send("主业务的问题"))
        try await waitForTurns(store)
        let replyA = try require(store.role?.messages.last)
        let business = try require(store.role)
        store.toggleStarred(messageID: replyA.id, for: business.id)
        try check(store.currentRoleStarredCount == 1)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.currentRoleStarredCount == 0)
        try check(store.currentRoleStarredMarkdown == nil)
        try check(store.send("开发的问题"))
        try await waitForTurns(store)
        let replyB = try require(store.role?.messages.last)
        store.toggleStarred(messageID: replyB.id, for: developer.id)
        try check(store.currentRoleStarredCount == 1)
        let markdown = try require(store.currentRoleStarredMarkdown)
        try check(markdown.contains("共 1 条收藏"))
        try check(markdown.contains("开发的结论。"))
        try check(!markdown.contains("主业务的结论。"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-starred" && $0.keys == "⌘⌥⇧7" })
        try check(KeyboardShortcuts.filter(query: "当前分支收藏").contains { $0.id == "copy-role-starred" })
    }

    func exportRoleStarredShortcut() async throws {
        // ⌃⌘S 导出当前分支收藏清单为 Markdown 文件：
        // 这一支没有收藏时没有可导的、菜单项禁用；
        // 主业务和开发各收藏一条时，站在开发这支导
        // 出的就是复制当前分支清单同一份 Markdown，
        // 只含开发那条。快捷键已登记，敲“导出当前
        // 分支收藏”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { role, _, _, _, _ in
            AgentReply(text: role.kind == .developer ? "开发的结论。" : "主业务的结论。")
        }
        try check(store.currentRoleStarredMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleStarredMarkdown == nil)
        try check(store.send("主业务的问题"))
        try await waitForTurns(store)
        let replyA = try require(store.role?.messages.last)
        let business = try require(store.role)
        store.toggleStarred(messageID: replyA.id, for: business.id)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.currentRoleStarredMarkdown == nil)
        try check(store.send("开发的问题"))
        try await waitForTurns(store)
        let replyB = try require(store.role?.messages.last)
        store.toggleStarred(messageID: replyB.id, for: developer.id)
        try check(store.currentRoleStarredCount == 1)
        let markdown = try require(store.currentRoleStarredMarkdown)
        try check(markdown.contains("共 1 条收藏"))
        try check(markdown.contains("开发的结论。"))
        try check(!markdown.contains("主业务的结论。"))
        try check(ConversationExport.filename(base: "收藏一览", fileExtension: "md")
            .hasPrefix("收藏一览-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-starred" && $0.keys == "⌃⌘S" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支收藏").contains { $0.id == "export-role-starred" })
    }

    func exportAllTemplatesShortcut() throws {
        // ⌘⌥⇧8 导出全部口令模板清单为 Markdown 文
        // 件：一条模板都没有时没有可导的、菜单项禁
        // 用；存了两条后导出的就是复制清单同一份
        // Markdown，空白模板不混进来。快捷键已登
        // 记，敲“导出全部口令模板”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.templateCount == 0)
        try check(store.allTemplatesMarkdown == nil)
        store.replaceTemplates([
            PromptTemplate(title: "查日志", body: "看一下最近的错误日志"),
            PromptTemplate(title: "发版检查", body: "跑一遍发版前检查"),
            PromptTemplate(title: "  ", body: "只有空白标题不算"),
        ])
        try check(store.templateCount == 2)
        let markdown = try require(store.allTemplatesMarkdown)
        try check(markdown.contains("# 常用口令模板"))
        try check(markdown.contains("共 2 条"))
        try check(markdown.contains("## 查日志"))
        try check(markdown.contains("## 发版检查"))
        try check(!markdown.contains("只有空白标题不算"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-templates" && $0.keys == "⌘⌥⇧8" })
        try check(KeyboardShortcuts.filter(query: "导出全部口令模板").contains { $0.id == "export-all-templates" })
    }

    func exportShortcutsShortcut() throws {
        // ⌘⌥⇧9 导出快捷键一览为 Markdown 文件：导出
        // 的就是复制一览同一份文本，条数和一览对得
        // 上，本轮新加的五项都在里面。快捷键已登记，
        // 敲“导出快捷键一览”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.shortcutCount == KeyboardShortcuts.all.count)
        let text = store.shortcutsText
        try check(text == KeyboardShortcuts.text(items: KeyboardShortcuts.all))
        try check(text.contains("⌘⌥⇧5 — 复制本项目收藏清单"))
        try check(text.contains("⌘⌥⇧9 — 导出快捷键一览为 Markdown 文件"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-shortcuts" && $0.keys == "⌘⌥⇧9" })
        try check(KeyboardShortcuts.filter(query: "导出快捷键一览").contains { $0.id == "export-shortcuts" })
    }

    func copyRoleAttachmentsShortcut() async throws {
        // ⌘⇧\ 复制当前分支附件清单：没建项目、或一个
        // 附件都没有时没有可复制的、菜单项禁用；发过
        // 带附件的消息后给出的清单带文件名和所在消息
        // 首行，和附件一览复制同一份 Markdown。快捷键
        // 已登记，敲“附件清单”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleAttachmentCount == 0)
        try check(store.currentRoleAttachmentsMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleAttachmentsMarkdown == nil)
        let roleID = try require(store.role?.id)
        try store.addAttachment(to: roleID) {
            try AttachmentDraft(name: "登录页.png", data: Data("png".utf8))
        }
        try check(store.send("看这张登录页"))
        try await waitForTurns(store)
        try check(store.currentRoleAttachmentCount == 1)
        let markdown = try require(store.currentRoleAttachmentsMarkdown)
        try check(markdown.contains("附件清单"))
        try check(markdown.contains("登录页.png"))
        try check(markdown.contains("看这张登录页"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-attachments" && $0.keys == "⌘⇧\\" })
        try check(KeyboardShortcuts.filter(query: "附件清单").contains { $0.id == "copy-role-attachments" })
    }

    func exportRoleAttachmentsShortcut() async throws {
        // ⌘⌥⇧4 导出当前分支附件清单为 Markdown 文
        // 件：一个附件都没有时没有可导的、菜单项禁
        // 用；发过带附件的消息后导出的就是复制清单同
        // 一份 Markdown，默认文件名带日期。快捷键已
        // 登记，敲“导出当前分支附件清单”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleAttachmentsMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleAttachmentsMarkdown == nil)
        let roleID = try require(store.role?.id)
        try store.addAttachment(to: roleID) {
            try AttachmentDraft(name: "登录页.png", data: Data("png".utf8))
        }
        try check(store.send("看这张登录页"))
        try await waitForTurns(store)
        try check(store.currentRoleAttachmentCount == 1)
        let markdown = try require(store.currentRoleAttachmentsMarkdown)
        try check(markdown.contains("登录页.png"))
        try check(markdown.contains("看这张登录页"))
        try check(ConversationExport.filename(base: "附件清单", fileExtension: "md")
            .hasPrefix("附件清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-attachments" && $0.keys == "⌘⌥⇧4" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支附件清单").contains { $0.id == "export-role-attachments" })
    }

    func copyProjectAttachmentsShortcut() async throws {
        // ⌃⌘A 复制当前项目附件清单：一个附件都没有时
        // 没有可复制的、菜单项禁用；主业务和开发各发
        // 一个附件、测试没发时，清单一支一段、两个都
        // 在，没附件的支不成段。快捷键已登记，敲“当
        // 前项目附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectAttachmentCount == 0)
        try check(store.currentProjectAttachmentsMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectAttachmentsMarkdown == nil)
        let businessID = try require(store.role?.id)
        try store.addAttachment(to: businessID) {
            try AttachmentDraft(name: "登录页.png", data: Data("png".utf8))
        }
        try check(store.send("看这张登录页"))
        try await waitForTurns(store)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try store.addAttachment(to: developer.id) {
            try AttachmentDraft(name: "崩溃日志.txt", data: Data("log".utf8))
        }
        try check(store.send("看这份崩溃日志"))
        try await waitForTurns(store)
        try check(store.currentProjectAttachmentCount == 2)
        let markdown = try require(store.currentProjectAttachmentsMarkdown)
        try check(markdown.contains("# 主业务 — 附件清单"))
        try check(markdown.contains("登录页.png"))
        try check(markdown.contains("# 开发 — 附件清单"))
        try check(markdown.contains("崩溃日志.txt"))
        try check(!markdown.contains("# 测试 — 附件清单"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-attachments" && $0.keys == "⌃⌘A" })
        try check(KeyboardShortcuts.filter(query: "当前项目附件").contains { $0.id == "copy-project-attachments" })
    }

    func jumpStarredRoleShortcut() async throws {
        // ⌃⌘J / ⌃⌘⇧J 上下跳有收藏消息的分支：没有
        // 收藏时没有落点、菜单项禁用；两个项目各有
        // 一支收藏了回复时，下一个跨项目绕过去、上
        // 一个退回来，当前这支有收藏也不原地打转。
        // 快捷键已登记，敲“有收藏消息的分支”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextStarredRoleTarget == nil)
        try check(!store.jumpToNextStarredRole())
        try check(!store.jumpToPreviousStarredRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲的问题"))
        try await waitForTurns(store)
        let replyA = try require(store.role?.messages.last)
        store.toggleStarred(messageID: replyA.id, for: businessA.id)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙的问题"))
        try await waitForTurns(store)
        let replyB = try require(store.role?.messages.last)
        store.toggleStarred(messageID: replyB.id, for: businessB.id)
        // 当前在乙的主业务（自己也有收藏）：下一个绕
        // 回甲的主业务，再下一个回到乙的主业务，上
        // 一个退回甲的主业务。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextStarredRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToNextStarredRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousStarredRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-starred-role" && $0.keys == "⌃⌘J" })
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-starred-role" && $0.keys == "⌃⌘⇧J" })
        try check(KeyboardShortcuts.filter(query: "有收藏消息的分支").contains { $0.id == "next-starred-role" })
    }

    func jumpAttachmentRoleShortcut() async throws {
        // ⌃⌘E / ⌃⌘⇧E 上下跳有附件的分支：没有附件
        // 时没有落点、菜单项禁用；两个项目各有一支
        // 发过带附件的消息时，下一个跨项目绕过去、
        // 上一个退回来，当前这支有附件也不原地打
        // 转。快捷键已登记，敲“有附件的分支”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextAttachmentRoleTarget == nil)
        try check(!store.jumpToNextAttachmentRole())
        try check(!store.jumpToPreviousAttachmentRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try store.addAttachment(to: businessA.id) {
            try AttachmentDraft(name: "甲的截图.png", data: Data("png".utf8))
        }
        try check(store.send("甲看这张图"))
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try store.addAttachment(to: businessB.id) {
            try AttachmentDraft(name: "乙的日志.txt", data: Data("log".utf8))
        }
        try check(store.send("乙看这份日志"))
        try await waitForTurns(store)
        // 当前在乙的主业务（自己也有附件）：下一个绕
        // 回甲的主业务，再下一个回到乙的主业务，上
        // 一个退回甲的主业务。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextAttachmentRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToNextAttachmentRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousAttachmentRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-attachment-role" && $0.keys == "⌃⌘E" })
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-attachment-role" && $0.keys == "⌃⌘⇧E" })
        try check(KeyboardShortcuts.filter(query: "有附件的分支").contains { $0.id == "next-attachment-role" })
    }

    func jumpOverdueRoleShortcut() throws {
        // ⌃⌘U / ⌃⌘⇧U 上下跳有超期待确认卡的分支：
        // 没有卡、或只有刚派的卡时没有落点、菜单项
        // 禁用；两个项目各有一支放了两天的卡时，下
        // 一个跨项目绕过去、上一个退回来。快捷键已
        // 登记，敲“超期待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextOverdueRoleTarget == nil)
        try check(!store.jumpToNextOverdueRole())
        try check(!store.jumpToPreviousOverdueRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲刚派的", brief: "刚派还没超期"))
        try check(store.nextOverdueRoleTarget == nil)
        let twoDaysAgo = Date().addingTimeInterval(-2 * 86400)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲放了两天的", brief: "被漏了的卡",
                                 created: twoDaysAgo))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了两天的", brief: "也被漏了的卡",
                                 created: twoDaysAgo))
        // 当前在乙的主业务：下一个先到乙的开发，再下
        // 一个绕回甲的开发，上一个退回乙的开发。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextOverdueRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextOverdueRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousOverdueRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-overdue-role" && $0.keys == "⌃⌘U" })
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-overdue-role" && $0.keys == "⌃⌘⇧U" })
        try check(KeyboardShortcuts.filter(query: "超期待确认").contains { $0.id == "next-overdue-role" })
    }

    func copyRolePendingShortcut() throws {
        // ⌃⌘P 复制当前分支待确认清单：没建项目、或发
        // 给这一支的待确认卡一张都没有时没有可复制
        // 的、菜单项禁用；发给开发和测试各一张时，站
        // 在开发只抄发给开发的那张，和总览按接收分支
        // 筛后复制同一份 Markdown。快捷键已登记，敲
        // “当前分支待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRolePendingCount == 0)
        try check(store.currentRolePendingMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRolePendingMarkdown == nil)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发的登录", brief: "实现登录表单"))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试的登录", brief: "测登录表单"))
        // 当前在主业务：发给主业务的待确认卡一张都没
        // 有，清单为空；切到开发只剩发给开发的那张。
        try check(store.currentRolePendingCount == 0)
        try check(store.currentRolePendingMarkdown == nil)
        store.selectRole(developer.id)
        try check(store.currentRolePendingCount == 1)
        let markdown = try require(store.currentRolePendingMarkdown)
        try check(markdown.contains("开发的登录"))
        try check(!markdown.contains("测试的登录"))
        let current = try require(store.project)
        try check(markdown == PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [current], targetID: developer.id)))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-pending" && $0.keys == "⌃⌘P" })
        try check(KeyboardShortcuts.filter(query: "当前分支待确认").contains { $0.id == "copy-role-pending" })
    }

    func exportRolePendingShortcut() throws {
        // ⌃⌘⇧P 导出当前分支待确认清单为 Markdown 文
        // 件：发给这一支的待确认卡一张都没有时没有可
        // 导的、菜单项禁用；发给开发和测试各一张时，
        // 站在开发导出的就是复制当前分支待确认清单同
        // 一份 Markdown，只含发给开发的那张，默认文件
        // 名带日期。快捷键已登记，敲“导出当前分支待
        // 确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRolePendingMarkdown == nil)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发的登录", brief: "实现登录表单"))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试的登录", brief: "测登录表单"))
        try check(store.currentRolePendingMarkdown == nil)
        store.selectRole(developer.id)
        try check(store.currentRolePendingCount == 1)
        let markdown = try require(store.currentRolePendingMarkdown)
        try check(markdown.contains("开发的登录"))
        try check(!markdown.contains("测试的登录"))
        try check(ConversationExport.filename(base: "待确认清单", fileExtension: "md")
            .hasPrefix("待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-pending" && $0.keys == "⌃⌘⇧P" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支待确认").contains { $0.id == "export-role-pending" })
    }

    func copyRoleHandoffRecordsShortcut() throws {
        // ⌃⌘C 复制当前分支交接记录：没建项目、或和这
        // 一支有关的卡一张都没有时没有可复制的、菜单
        // 项禁用；主业务派给开发、开发派给测试各一张
        // 时，站在开发两张都在（收到的一张、派出去的
        // 一张），站在测试只有派给测试的那张。快捷键
        // 已登记，敲“当前分支交接”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleHandoffCount == 0)
        try check(store.currentRoleHandoffMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleHandoffMarkdown == nil)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "实现登录", brief: "按 PRD 实现登录表单",
                                 acceptance: "登录成功跳首页"))
        store.saveCard(RelayCard(source: developer.id, target: tester.id,
                                 title: "测登录", brief: "测登录表单的异常分支"))
        store.selectRole(developer.id)
        try check(store.currentRoleHandoffCount == 2)
        let markdown = try require(store.currentRoleHandoffMarkdown)
        try check(markdown.contains("示例 · 开发 — 交接记录"))
        try check(markdown.contains("实现登录"))
        try check(markdown.contains("测登录"))
        store.selectRole(tester.id)
        try check(store.currentRoleHandoffCount == 1)
        let testerMarkdown = try require(store.currentRoleHandoffMarkdown)
        try check(testerMarkdown.contains("测登录"))
        try check(!testerMarkdown.contains("实现登录"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-handoff-records" && $0.keys == "⌃⌘C" })
        try check(KeyboardShortcuts.filter(query: "当前分支交接").contains { $0.id == "copy-role-handoff-records" })
    }

    func exportRoleHandoffRecordsShortcut() throws {
        // ⌃⌘⇧C 导出当前分支交接记录为 Markdown 文
        // 件：和这一支有关的卡一张都没有时没有可导
        // 的、菜单项禁用；主业务派给开发、开发派给测
        // 试各一张时，站在开发导出的就是复制当前分支
        // 交接记录同一份 Markdown，两张都在，默认文件
        // 名带日期。快捷键已登记，敲“导出当前分支交
        // 接”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentRoleHandoffMarkdown == nil)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "实现登录", brief: "按 PRD 实现登录表单"))
        store.saveCard(RelayCard(source: developer.id, target: tester.id,
                                 title: "测登录", brief: "测登录表单的异常分支"))
        store.selectRole(developer.id)
        try check(store.currentRoleHandoffCount == 2)
        let markdown = try require(store.currentRoleHandoffMarkdown)
        try check(markdown.contains("示例 · 开发 — 交接记录"))
        try check(markdown.contains("实现登录"))
        try check(markdown.contains("测登录"))
        try check(ConversationExport.filename(base: "交接记录", fileExtension: "md")
            .hasPrefix("交接记录-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-handoff-records" && $0.keys == "⌃⌘⇧C" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支交接").contains { $0.id == "export-role-handoff-records" })
    }

    func reviewNextOverdueCardShortcut() throws {
        // ⌃⌘I 审下一张超期待确认卡：没有卡、或只有刚
        // 派的卡时没有落点、菜单项禁用；甲有一张放了
        // 三天的、乙有一张放了两天的时，先审甲放最久
        // 的那张并切到甲的开发，刚派的卡不混进来。快
        // 捷键已登记，敲“超期待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.overdueCardTotal == 0)
        try check(store.nextOverdueCardTarget == nil)
        try check(!store.reviewNextOverdueCard())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲刚派的", brief: "刚派还没超期"))
        try check(store.overdueCardTotal == 0)
        try check(store.nextOverdueCardTarget == nil)
        let oldest = RelayCard(source: businessA.id, target: developerA.id,
                               title: "甲放了三天的", brief: "被漏了最久",
                               created: Date().addingTimeInterval(-3 * 86400))
        store.saveCard(oldest)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了两天的", brief: "也被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        try check(store.overdueCardTotal == 2)
        try check(store.reviewNextOverdueCard())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.pendingCardJump == oldest.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-next-overdue-card" && $0.keys == "⌃⌘I" })
        try check(KeyboardShortcuts.filter(query: "超期待确认").contains { $0.id == "review-next-overdue-card" })
    }

    func copyAllOverduePendingShortcut() throws {
        // ⌃⌘M 复制全部超期待确认清单：没有卡、或只有
        // 刚派的卡时没有可复制的、菜单项禁用；甲乙各
        // 有一张放了两天的、甲还有一张刚派的时，两张
        // 超期的都在、刚派的不混进来，和总览只看超期
        // 后复制同一份 Markdown。快捷键已登记，敲“全
        // 部超期待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allOverduePendingMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲刚派的", brief: "刚派还没超期"))
        try check(store.allOverduePendingMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲放了两天的", brief: "被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了两天的", brief: "也被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        try check(store.overdueCardTotal == 2)
        let markdown = try require(store.allOverduePendingMarkdown)
        try check(markdown.contains("甲放了两天的"))
        try check(markdown.contains("乙放了两天的"))
        try check(!markdown.contains("甲刚派的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-overdue-pending" && $0.keys == "⌃⌘M" })
        try check(KeyboardShortcuts.filter(query: "全部超期待确认").contains { $0.id == "copy-all-overdue-pending" })
    }

    func exportAllOverduePendingShortcut() throws {
        // ⌃⌘⇧M 导出全部超期待确认清单为 Markdown 文
        // 件：只有刚派的卡时没有可导的、菜单项禁用；
        // 甲乙各有一张放了两天的时，导出的就是复制全
        // 部超期待确认清单同一份 Markdown，两张都在、
        // 刚派的不混进来，默认文件名带日期。快捷键已
        // 登记，敲“导出全部超期待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲刚派的", brief: "刚派还没超期"))
        try check(store.allOverduePendingMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲放了两天的", brief: "被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了两天的", brief: "也被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        try check(store.overdueCardTotal == 2)
        let markdown = try require(store.allOverduePendingMarkdown)
        try check(markdown.contains("甲放了两天的"))
        try check(markdown.contains("乙放了两天的"))
        try check(!markdown.contains("甲刚派的"))
        try check(ConversationExport.filename(base: "超期待确认清单", fileExtension: "md")
            .hasPrefix("超期待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-overdue-pending" && $0.keys == "⌃⌘⇧M" })
        try check(KeyboardShortcuts.filter(query: "导出全部超期待确认").contains { $0.id == "export-all-overdue-pending" })
    }

    func copyProjectOverduePendingShortcut() throws {
        // ⌃⌘N 复制当前项目超期待确认清单：没建项目、
        // 或本项目只有刚派的卡时没有可复制的、菜单项
        // 禁用；甲乙各有一张放了两天的、甲还有一张刚
        // 派的时，站在甲只抄甲超期的那张，乙的和刚派
        // 的都不混进来。快捷键已登记，敲“当前项目超
        // 期待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectOverdueCount == 0)
        try check(store.currentProjectOverdueMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲刚派的", brief: "刚派还没超期"))
        try check(store.currentProjectOverdueMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲放了两天的", brief: "被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了两天的", brief: "也被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        // 当前在乙：只抄乙超期的那张；切回甲只抄甲的。
        try check(store.currentProjectOverdueCount == 1)
        let markdownB = try require(store.currentProjectOverdueMarkdown)
        try check(markdownB.contains("乙放了两天的"))
        try check(!markdownB.contains("甲放了两天的"))
        store.selectProject(projectA.id)
        try check(store.currentProjectOverdueCount == 1)
        let markdownA = try require(store.currentProjectOverdueMarkdown)
        try check(markdownA.contains("甲放了两天的"))
        try check(!markdownA.contains("甲刚派的"))
        try check(!markdownA.contains("乙放了两天的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-overdue-pending" && $0.keys == "⌃⌘N" })
        try check(KeyboardShortcuts.filter(query: "当前项目超期待确认").contains { $0.id == "copy-project-overdue-pending" })
    }

    func exportProjectOverduePendingShortcut() throws {
        // ⌃⌘⇧N 导出当前项目超期待确认清单为 Markdown
        // 文件：本项目只有刚派的卡时没有可导的、菜单
        // 项禁用；甲乙各有一张放了两天的时，站在乙导
        // 出的就是复制当前项目超期待确认清单同一份
        // Markdown，只含乙超期的那张，默认文件名带日
        // 期。快捷键已登记，敲“导出当前项目超期待确
        // 认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲刚派的", brief: "刚派还没超期"))
        try check(store.currentProjectOverdueMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲放了两天的", brief: "被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了两天的", brief: "也被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        try check(store.currentProjectOverdueCount == 1)
        let markdown = try require(store.currentProjectOverdueMarkdown)
        try check(markdown.contains("乙放了两天的"))
        try check(!markdown.contains("甲放了两天的"))
        try check(!markdown.contains("甲刚派的"))
        try check(ConversationExport.filename(base: "超期待确认清单", fileExtension: "md")
            .hasPrefix("超期待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-overdue-pending" && $0.keys == "⌃⌘⇧N" })
        try check(KeyboardShortcuts.filter(query: "导出当前项目超期待确认").contains { $0.id == "export-project-overdue-pending" })
    }

    func reviewProjectOverdueCardShortcut() throws {
        // ⌃⌘⇧I 审本项目下一张超期待确认卡：没建项
        // 目、或本项目只有刚派的卡时没有落点、菜单项
        // 禁用；甲有一张放了三天的、乙有一张放了两天
        // 的和一张刚派的时，站在乙只审乙放最久的超期
        // 卡，不被甲更老的带走。快捷键已登记，敲“本
        // 项目下一张超期”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectNextOverdueCardTarget == nil)
        try check(!store.reviewNextOverdueCardInCurrentProject())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲刚派的", brief: "刚派还没超期"))
        try check(store.currentProjectNextOverdueCardTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲放了三天的", brief: "被漏了最久",
                                 created: Date().addingTimeInterval(-3 * 86400)))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        let cardB = RelayCard(source: businessB.id, target: developerB.id,
                              title: "乙放了两天的", brief: "也被漏了",
                              created: Date().addingTimeInterval(-2 * 86400))
        store.saveCard(cardB)
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙刚派的", brief: "刚派还没超期"))
        try check(store.currentProjectOverdueCount == 1)
        try check(store.reviewNextOverdueCardInCurrentProject())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.pendingCardJump == cardB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-project-overdue-card" && $0.keys == "⌃⌘⇧I" })
        try check(KeyboardShortcuts.filter(query: "本项目下一张超期").contains { $0.id == "review-project-overdue-card" })
    }

    func copyRoleOverduePendingShortcut() throws {
        // ⌃⌘K 复制当前分支超期待确认清单：没建项
        // 目、或发给这一支的只有刚派的卡时没有可复制
        // 的、菜单项禁用；发给开发和测试各一张放了两
        // 天的、开发还有一张刚派的时，站在开发只抄发
        // 给开发超期的那张。快捷键已登记，敲“当前分
        // 支超期待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleOverdueMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发刚派的", brief: "刚派还没超期"))
        store.selectRole(developer.id)
        try check(store.currentRoleOverdueMarkdown == nil)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发放了两天的", brief: "被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试放了两天的", brief: "也被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        try check(store.currentRoleOverdueCount == 1)
        let markdown = try require(store.currentRoleOverdueMarkdown)
        try check(markdown.contains("开发放了两天的"))
        try check(!markdown.contains("测试放了两天的"))
        try check(!markdown.contains("开发刚派的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-overdue-pending" && $0.keys == "⌃⌘K" })
        try check(KeyboardShortcuts.filter(query: "当前分支超期待确认").contains { $0.id == "copy-role-overdue-pending" })
    }

    func exportRoleOverduePendingShortcut() throws {
        // ⌃⌘⇧K 导出当前分支超期待确认清单为
        // Markdown 文件：发给这一支的只有刚派的卡时
        // 没有可导的、菜单项禁用；发给开发和测试各一
        // 张放了两天的时，站在开发导出的就是复制当前
        // 分支超期待确认清单同一份 Markdown，只含发
        // 给开发超期的那张，默认文件名带日期。快捷键
        // 已登记，敲“导出当前分支超期待确认”能查
        // 到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发刚派的", brief: "刚派还没超期"))
        store.selectRole(developer.id)
        try check(store.currentRoleOverdueMarkdown == nil)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发放了两天的", brief: "被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试放了两天的", brief: "也被漏了",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        try check(store.currentRoleOverdueCount == 1)
        let markdown = try require(store.currentRoleOverdueMarkdown)
        try check(markdown.contains("开发放了两天的"))
        try check(!markdown.contains("测试放了两天的"))
        try check(!markdown.contains("开发刚派的"))
        try check(ConversationExport.filename(base: "超期待确认清单", fileExtension: "md")
            .hasPrefix("超期待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-overdue-pending" && $0.keys == "⌃⌘⇧K" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支超期待确认").contains { $0.id == "export-role-overdue-pending" })
    }

    func copyAllUncheckedAcceptanceShortcut() throws {
        // ⌃⌘V 复制全部验收未完成清单：没有卡、或只有
        // 没写验收和全勾完的卡时没有可复制的、菜单项
        // 禁用；甲乙各有一张验收没勾完的、甲还有一张
        // 全勾完和一张没写验收的时，两张没勾完的都
        // 在，其余不混进来。快捷键已登记，敲“全部验
        // 收未完成”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allUncheckedAcceptanceMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写验收的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲全勾完的", brief: "验收都过了",
                                 acceptance: "登录成功跳首页\n密码错有提示",
                                 checkedAcceptance: [0, 1]))
        try check(store.allUncheckedAcceptanceMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没勾完的", brief: "还差一项",
                                 acceptance: "登录成功跳首页\n密码错有提示",
                                 checkedAcceptance: [0]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙没勾完的", brief: "一项都没勾",
                                 acceptance: "列表能翻页"))
        try check(store.uncheckedAcceptanceTotal == 2)
        let markdown = try require(store.allUncheckedAcceptanceMarkdown)
        try check(markdown.contains("甲没勾完的"))
        try check(markdown.contains("乙没勾完的"))
        try check(!markdown.contains("甲全勾完的"))
        try check(!markdown.contains("甲没写验收的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-unchecked-acceptance" && $0.keys == "⌃⌘V" })
        try check(KeyboardShortcuts.filter(query: "全部验收未完成").contains { $0.id == "copy-all-unchecked-acceptance" })
    }

    func exportAllUncheckedAcceptanceShortcut() throws {
        // ⌃⌘⇧V 导出全部验收未完成清单为 Markdown
        // 文件：只有全勾完的卡时没有可导的、菜单项禁
        // 用；甲乙各有一张验收没勾完的时，导出的就是
        // 复制全部验收未完成清单同一份 Markdown，两
        // 张都在、全勾完的不混进来，默认文件名带日
        // 期。快捷键已登记，敲“导出全部验收未完成”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲全勾完的", brief: "验收都过了",
                                 acceptance: "登录成功跳首页",
                                 checkedAcceptance: [0]))
        try check(store.allUncheckedAcceptanceMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没勾完的", brief: "还差一项",
                                 acceptance: "登录成功跳首页\n密码错有提示",
                                 checkedAcceptance: [0]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙没勾完的", brief: "一项都没勾",
                                 acceptance: "列表能翻页"))
        try check(store.uncheckedAcceptanceTotal == 2)
        let markdown = try require(store.allUncheckedAcceptanceMarkdown)
        try check(markdown.contains("甲没勾完的"))
        try check(markdown.contains("乙没勾完的"))
        try check(!markdown.contains("甲全勾完的"))
        try check(ConversationExport.filename(base: "验收未完成清单", fileExtension: "md")
            .hasPrefix("验收未完成清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-unchecked-acceptance" && $0.keys == "⌃⌘⇧V" })
        try check(KeyboardShortcuts.filter(query: "导出全部验收未完成").contains { $0.id == "export-all-unchecked-acceptance" })
    }

    func copyProjectUncheckedAcceptanceShortcut() throws {
        // ⌃⌘G 复制当前项目验收未完成清单：没建项目、
        // 或本项目只有没写验收和全勾完的卡时没有可
        // 复制的、菜单项禁用；甲乙各有一张验收没勾
        // 完的、甲还有一张全勾完和一张没写验收的
        // 时，站在甲只抄甲没勾完的那张，乙的和其余
        // 不混进来。快捷键已登记，敲“当前项目验收
        // 未完成”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectUncheckedAcceptanceCount == 0)
        try check(store.currentProjectUncheckedAcceptanceMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写验收的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲全勾完的", brief: "验收都过了",
                                 acceptance: "登录成功跳首页\n密码错有提示",
                                 checkedAcceptance: [0, 1]))
        try check(store.currentProjectUncheckedAcceptanceMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没勾完的", brief: "还差一项",
                                 acceptance: "登录成功跳首页\n密码错有提示",
                                 checkedAcceptance: [0]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙没勾完的", brief: "一项都没勾",
                                 acceptance: "列表能翻页"))
        store.selectProject(projectA.id)
        try check(store.currentProjectUncheckedAcceptanceCount == 1)
        let markdown = try require(store.currentProjectUncheckedAcceptanceMarkdown)
        try check(markdown.contains("甲没勾完的"))
        try check(!markdown.contains("乙没勾完的"))
        try check(!markdown.contains("甲全勾完的"))
        try check(!markdown.contains("甲没写验收的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-unchecked-acceptance" && $0.keys == "⌃⌘G" })
        try check(KeyboardShortcuts.filter(query: "当前项目验收未完成").contains { $0.id == "copy-project-unchecked-acceptance" })
    }

    func exportProjectUncheckedAcceptanceShortcut() throws {
        // ⌃⌘⇧G 导出当前项目验收未完成清单：导出的
        // 就是 ⌃⌘G 复制的同一份清单、只含当前项目
        // 一段，默认文件名带日期；本项目只有全勾完
        // 的卡时没有可导出的、菜单项禁用，别项目的
        // 没勾完不算进来。快捷键已登记，敲“导出当
        // 前项目验收未完成”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲全勾完的", brief: "验收都过了",
                                 acceptance: "登录成功跳首页",
                                 checkedAcceptance: [0]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙没勾完的", brief: "一项都没勾",
                                 acceptance: "列表能翻页"))
        store.selectProject(projectA.id)
        try check(store.currentProjectUncheckedAcceptanceMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没勾完的", brief: "一项都没勾",
                                 acceptance: "导出带日期"))
        try check(store.currentProjectUncheckedAcceptanceCount == 1)
        let markdown = try require(store.currentProjectUncheckedAcceptanceMarkdown)
        try check(markdown.contains("甲没勾完的"))
        try check(!markdown.contains("乙没勾完的"))
        try check(ConversationExport.filename(base: "验收未完成清单", fileExtension: "md").hasPrefix("验收未完成清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-unchecked-acceptance" && $0.keys == "⌃⌘⇧G" })
        try check(KeyboardShortcuts.filter(query: "导出当前项目验收未完成").contains { $0.id == "export-project-unchecked-acceptance" })
    }

    func copyRoleUncheckedAcceptanceShortcut() throws {
        // ⌃⌘X 复制当前分支验收未完成清单：没建项
        // 目、或派给这一支的只有全勾完的卡时没有可
        // 复制的、菜单项禁用；开发和测试各有一张验
        // 收没勾完的、开发还有一张全勾完的时，站在
        // 开发只抄派给开发没勾完的那张，测试的和全
        // 勾完的不混进来。快捷键已登记，敲“当前分
        // 支验收未完成”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleUncheckedAcceptanceCount == 0)
        try check(store.currentRoleUncheckedAcceptanceMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发全勾完的", brief: "验收都过了",
                                 acceptance: "登录成功跳首页",
                                 checkedAcceptance: [0]))
        store.selectRole(developer.id)
        try check(store.currentRoleUncheckedAcceptanceMarkdown == nil)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发没勾完的", brief: "还差一项",
                                 acceptance: "登录成功跳首页\n密码错有提示",
                                 checkedAcceptance: [0]))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试没勾完的", brief: "一项都没勾",
                                 acceptance: "回归跑一遍"))
        try check(store.currentRoleUncheckedAcceptanceCount == 1)
        let markdown = try require(store.currentRoleUncheckedAcceptanceMarkdown)
        try check(markdown.contains("开发没勾完的"))
        try check(!markdown.contains("测试没勾完的"))
        try check(!markdown.contains("开发全勾完的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-unchecked-acceptance" && $0.keys == "⌃⌘X" })
        try check(KeyboardShortcuts.filter(query: "当前分支验收未完成").contains { $0.id == "copy-role-unchecked-acceptance" })
    }

    func exportRoleUncheckedAcceptanceShortcut() throws {
        // ⌃⌘⇧X 导出当前分支验收未完成清单：导出的
        // 就是 ⌃⌘X 复制的同一份清单、只留派给这一
        // 支且验收没勾完的卡，默认文件名带日期；这
        // 一支只有全勾完的卡时没有可导出的、菜单项
        // 禁用，派给别的分支的没勾完不算进来。快捷
        // 键已登记，敲“导出当前分支验收未完成”能
        // 查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发全勾完的", brief: "验收都过了",
                                 acceptance: "登录成功跳首页",
                                 checkedAcceptance: [0]))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试没勾完的", brief: "一项都没勾",
                                 acceptance: "回归跑一遍"))
        store.selectRole(developer.id)
        try check(store.currentRoleUncheckedAcceptanceMarkdown == nil)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发没勾完的", brief: "一项都没勾",
                                 acceptance: "导出带日期"))
        try check(store.currentRoleUncheckedAcceptanceCount == 1)
        let markdown = try require(store.currentRoleUncheckedAcceptanceMarkdown)
        try check(markdown.contains("开发没勾完的"))
        try check(!markdown.contains("测试没勾完的"))
        try check(ConversationExport.filename(base: "验收未完成清单", fileExtension: "md").hasPrefix("验收未完成清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-unchecked-acceptance" && $0.keys == "⌃⌘⇧X" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支验收未完成").contains { $0.id == "export-role-unchecked-acceptance" })
    }

    func reviewNextUncheckedAcceptanceCardShortcut() throws {
        // ⌃⌘Z 审下一张验收未完成卡：没有卡、或只有
        // 没写验收和全勾完的卡时没有落点、菜单项禁
        // 用；甲有一张放了三天验收没勾完的、乙有一张
        // 放了两天的时，先审甲放最久的那张并切到甲的
        // 开发，没写验收和全勾完的不混进来。快捷键已
        // 登记，敲“验收未完成卡”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.uncheckedAcceptanceTotal == 0)
        try check(store.nextUncheckedAcceptanceCardTarget == nil)
        try check(!store.reviewNextUncheckedAcceptanceCard())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写验收的", brief: "先派了再说",
                                 created: Date().addingTimeInterval(-4 * 86400)))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲全勾完的", brief: "验收都过了",
                                 acceptance: "登录成功跳首页",
                                 created: Date().addingTimeInterval(-4 * 86400),
                                 checkedAcceptance: [0]))
        try check(store.uncheckedAcceptanceTotal == 0)
        try check(store.nextUncheckedAcceptanceCardTarget == nil)
        let oldest = RelayCard(source: businessA.id, target: developerA.id,
                               title: "甲放了三天的", brief: "验收还没勾完",
                               acceptance: "登录成功跳首页\n密码错有提示",
                               created: Date().addingTimeInterval(-3 * 86400),
                               checkedAcceptance: [0])
        store.saveCard(oldest)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了两天的", brief: "验收也没勾完",
                                 acceptance: "列表能翻页",
                                 created: Date().addingTimeInterval(-2 * 86400)))
        try check(store.uncheckedAcceptanceTotal == 2)
        try check(store.reviewNextUncheckedAcceptanceCard())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.pendingCardJump == oldest.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-next-unchecked-acceptance-card" && $0.keys == "⌃⌘Z" })
        try check(KeyboardShortcuts.filter(query: "验收未完成卡").contains { $0.id == "review-next-unchecked-acceptance-card" })
    }

    func copyAllNotedPendingShortcut() throws {
        // ⌃⌥⌘N 复制全部有备注待确认清单：没有卡、
        // 或只有没写备注和备注只有空白的卡时没有可
        // 复制的、菜单项禁用；甲乙各有一张写了备注
        // 的、甲还有一张没写备注和一张备注只有空白
        // 的时，两张写了备注的都在，其余不混进来。
        // 快捷键已登记，敲“全部有备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allNotedPendingMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写备注的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲备注空白的", brief: "写了等于没写",
                                 note: "   "))
        try check(store.allNotedPendingMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲写了备注的", brief: "等接口定版",
                                 note: "等后端接口定版再确认"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙写了备注的", brief: "要跟产品对一下",
                                 note: "先跟产品对口径"))
        try check(store.notedCardTotal == 2)
        let markdown = try require(store.allNotedPendingMarkdown)
        try check(markdown.contains("甲写了备注的"))
        try check(markdown.contains("乙写了备注的"))
        try check(!markdown.contains("甲没写备注的"))
        try check(!markdown.contains("甲备注空白的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-noted-pending" && $0.keys == "⌃⌥⌘N" })
        try check(KeyboardShortcuts.filter(query: "全部有备注").contains { $0.id == "copy-all-noted-pending" })
    }

    func exportAllNotedPendingShortcut() throws {
        // ⌃⌥⌘⇧N 导出全部有备注待确认清单为
        // Markdown 文件：只有没写备注的卡时没有可
        // 导的、菜单项禁用；甲乙各有一张写了备注
        // 的时，导出的就是复制全部有备注待确认清
        // 单同一份 Markdown，两张都在、没写备注
        // 的不混进来，默认文件名带日期。快捷键已
        // 登记，敲“导出全部有备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写备注的", brief: "先派了再说"))
        try check(store.allNotedPendingMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲写了备注的", brief: "等接口定版",
                                 note: "等后端接口定版再确认"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙写了备注的", brief: "要跟产品对一下",
                                 note: "先跟产品对口径"))
        try check(store.notedCardTotal == 2)
        let markdown = try require(store.allNotedPendingMarkdown)
        try check(markdown.contains("甲写了备注的"))
        try check(markdown.contains("乙写了备注的"))
        try check(!markdown.contains("甲没写备注的"))
        try check(ConversationExport.filename(base: "有备注待确认清单", fileExtension: "md")
            .hasPrefix("有备注待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-noted-pending" && $0.keys == "⌃⌥⌘⇧N" })
        try check(KeyboardShortcuts.filter(query: "导出全部有备注").contains { $0.id == "export-all-noted-pending" })
    }

    func copyProjectNotedPendingShortcut() throws {
        // ⌃⌥⌘P 复制当前项目有备注待确认清单：没建
        // 项目、或本项目只有没写备注和备注只有空白
        // 的卡时没有可复制的、菜单项禁用；甲乙各有
        // 一张写了备注的、甲还有一张没写备注和一张
        // 备注只有空白的时，站在甲只抄甲写了备注的
        // 那张，乙的和其余不混进来。快捷键已登记，
        // 敲“当前项目有备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectNotedCount == 0)
        try check(store.currentProjectNotedMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写备注的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲备注空白的", brief: "写了等于没写",
                                 note: "   "))
        try check(store.currentProjectNotedMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲写了备注的", brief: "等接口定版",
                                 note: "等后端接口定版再确认"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙写了备注的", brief: "要跟产品对一下",
                                 note: "先跟产品对口径"))
        store.selectProject(projectA.id)
        try check(store.currentProjectNotedCount == 1)
        let markdown = try require(store.currentProjectNotedMarkdown)
        try check(markdown.contains("甲写了备注的"))
        try check(!markdown.contains("乙写了备注的"))
        try check(!markdown.contains("甲没写备注的"))
        try check(!markdown.contains("甲备注空白的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-noted-pending" && $0.keys == "⌃⌥⌘P" })
        try check(KeyboardShortcuts.filter(query: "当前项目有备注").contains { $0.id == "copy-project-noted-pending" })
    }

    func exportProjectNotedPendingShortcut() throws {
        // ⌃⌥⌘⇧P 导出当前项目有备注待确认清单：
        // 导出的就是 ⌃⌥⌘P 复制的同一份清单、只含
        // 当前项目一段，默认文件名带日期；本项目只
        // 有没写备注的卡时没有可导出的、菜单项禁
        // 用，别项目写了备注的不算进来。快捷键已登
        // 记，敲“导出当前项目有备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写备注的", brief: "先派了再说"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙写了备注的", brief: "要跟产品对一下",
                                 note: "先跟产品对口径"))
        store.selectProject(projectA.id)
        try check(store.currentProjectNotedMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲写了备注的", brief: "等接口定版",
                                 note: "等后端接口定版再确认"))
        try check(store.currentProjectNotedCount == 1)
        let markdown = try require(store.currentProjectNotedMarkdown)
        try check(markdown.contains("甲写了备注的"))
        try check(!markdown.contains("乙写了备注的"))
        try check(ConversationExport.filename(base: "有备注待确认清单", fileExtension: "md").hasPrefix("有备注待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-noted-pending" && $0.keys == "⌃⌥⌘⇧P" })
        try check(KeyboardShortcuts.filter(query: "导出当前项目有备注").contains { $0.id == "export-project-noted-pending" })
    }

    func copyRoleNotedPendingShortcut() throws {
        // ⌃⌥⌘B 复制当前分支有备注待确认清单：没建
        // 项目、或派给这一支的只有没写备注和备注只
        // 有空白的卡时没有可复制的、菜单项禁用；派
        // 给开发和测试各一张写了备注的、开发还有一
        // 张没写备注和一张备注只有空白的时，站在开
        // 发只抄派给开发写了备注的那张。快捷键已登
        // 记，敲“当前分支有备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleNotedCount == 0)
        try check(store.currentRoleNotedMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发没写备注的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发备注空白的", brief: "写了等于没写",
                                 note: "   "))
        store.selectRole(developer.id)
        try check(store.currentRoleNotedMarkdown == nil)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发写了备注的", brief: "等接口定版",
                                 note: "等后端接口定版再确认"))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试写了备注的", brief: "要跟产品对一下",
                                 note: "先跟产品对口径"))
        try check(store.currentRoleNotedCount == 1)
        let markdown = try require(store.currentRoleNotedMarkdown)
        try check(markdown.contains("开发写了备注的"))
        try check(!markdown.contains("测试写了备注的"))
        try check(!markdown.contains("开发没写备注的"))
        try check(!markdown.contains("开发备注空白的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-noted-pending" && $0.keys == "⌃⌥⌘B" })
        try check(KeyboardShortcuts.filter(query: "当前分支有备注").contains { $0.id == "copy-role-noted-pending" })
    }

    func exportRoleNotedPendingShortcut() throws {
        // ⌃⌥⌘⇧B 导出当前分支有备注待确认清单为
        // Markdown 文件：派给这一支的只有没写备注
        // 的卡时没有可导的、菜单项禁用；派给开发和
        // 测试各一张写了备注的时，站在开发导出的就
        // 是复制当前分支有备注待确认清单同一份
        // Markdown，只含派给开发写了备注的那张，
        // 默认文件名带日期。快捷键已登记，敲“导出
        // 当前分支有备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发没写备注的", brief: "先派了再说"))
        store.selectRole(developer.id)
        try check(store.currentRoleNotedMarkdown == nil)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发写了备注的", brief: "等接口定版",
                                 note: "等后端接口定版再确认"))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试写了备注的", brief: "要跟产品对一下",
                                 note: "先跟产品对口径"))
        try check(store.currentRoleNotedCount == 1)
        let markdown = try require(store.currentRoleNotedMarkdown)
        try check(markdown.contains("开发写了备注的"))
        try check(!markdown.contains("测试写了备注的"))
        try check(!markdown.contains("开发没写备注的"))
        try check(ConversationExport.filename(base: "有备注待确认清单", fileExtension: "md")
            .hasPrefix("有备注待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-noted-pending" && $0.keys == "⌃⌥⌘⇧B" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支有备注").contains { $0.id == "export-role-noted-pending" })
    }

    func reviewNextNotedCardShortcut() throws {
        // ⌃⌥⌘I 审下一张有备注待确认卡：没建项目、
        // 或只有没写备注和备注只有空白的卡时没有落
        // 点、菜单项禁用；甲有一张放了两天写了备注
        // 的、乙有一张放了三天的时，先审乙放最久的
        // 那张并切到乙的开发。快捷键已登记，敲“下
        // 一张有备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextNotedCardTarget == nil)
        try check(!store.reviewNextNotedCard())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写备注的", brief: "先派了再说",
                                 created: Date().addingTimeInterval(-4 * 86400)))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲备注空白的", brief: "写了等于没写",
                                 created: Date().addingTimeInterval(-4 * 86400),
                                 note: "   "))
        try check(store.nextNotedCardTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲放了两天的", brief: "等接口定版",
                                 created: Date().addingTimeInterval(-2 * 86400),
                                 note: "等后端接口定版再确认"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        let oldest = RelayCard(source: businessB.id, target: developerB.id,
                               title: "乙放了三天的", brief: "要跟产品对一下",
                               created: Date().addingTimeInterval(-3 * 86400),
                               note: "先跟产品对口径")
        store.saveCard(oldest)
        store.selectProject(projectA.id)
        try check(store.notedCardTotal == 2)
        try check(store.reviewNextNotedCard())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.pendingCardJump == oldest.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-next-noted-card" && $0.keys == "⌃⌥⌘I" })
        try check(KeyboardShortcuts.filter(query: "下一张有备注").contains { $0.id == "review-next-noted-card" })
    }

    func reviewProjectNextNotedCardShortcut() throws {
        // ⌃⌥⌘⇧I 审本项目下一张有备注待确认卡：没
        // 建项目、或本项目只有没写备注和备注只有空
        // 白的卡时没有落点、菜单项禁用；乙有一张放
        // 了三天写了备注的、甲有一张放了两天的时，
        // 站在甲先审甲放最久的那张并切到甲的开发，
        // 别项目更老的卡不混进来。快捷键已登记，敲
        // “本项目下一张有备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectNextNotedCardTarget == nil)
        try check(!store.reviewNextNotedCardInCurrentProject())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写备注的", brief: "先派了再说",
                                 created: Date().addingTimeInterval(-4 * 86400)))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲备注空白的", brief: "写了等于没写",
                                 created: Date().addingTimeInterval(-4 * 86400),
                                 note: "   "))
        try check(store.currentProjectNextNotedCardTarget == nil)
        let oldest = RelayCard(source: businessA.id, target: developerA.id,
                               title: "甲放了两天的", brief: "等接口定版",
                               created: Date().addingTimeInterval(-2 * 86400),
                               note: "等后端接口定版再确认")
        store.saveCard(oldest)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了三天的", brief: "要跟产品对一下",
                                 created: Date().addingTimeInterval(-3 * 86400),
                                 note: "先跟产品对口径"))
        store.selectProject(projectA.id)
        try check(store.currentProjectNotedCount == 1)
        try check(store.reviewNextNotedCardInCurrentProject())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.pendingCardJump == oldest.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-project-next-noted-card" && $0.keys == "⌃⌥⌘⇧I" })
        try check(KeyboardShortcuts.filter(query: "本项目下一张有备注").contains { $0.id == "review-project-next-noted-card" })
    }

    func copyAllAttachmentPendingShortcut() throws {
        // ⌃⌥⌘A 复制全部有附件待确认清单：没有卡、
        // 或只有没带附件和附件是空数组的卡时没有可
        // 复制的、菜单项禁用；甲乙各有一张带了附件
        // 的、甲还有一张没带附件和一张附件空数组的
        // 时，两张带了附件的都在，其余不混进来。快
        // 捷键已登记，敲“全部有附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allAttachmentPendingMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没带附件的", brief: "纯口令派单"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲附件空数组的", brief: "附件被摘掉了",
                                 attachments: []))
        try check(store.allAttachmentPendingMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲带了截图的", brief: "照截图改登录页",
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙带了日志的", brief: "看日志查崩溃",
                                 attachments: [RelayAttachment(name: "崩溃日志.txt", isImage: false)]))
        try check(store.attachmentCardTotal == 2)
        let markdown = try require(store.allAttachmentPendingMarkdown)
        try check(markdown.contains("甲带了截图的"))
        try check(markdown.contains("乙带了日志的"))
        try check(!markdown.contains("甲没带附件的"))
        try check(!markdown.contains("甲附件空数组的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-attachment-pending" && $0.keys == "⌃⌥⌘A" })
        try check(KeyboardShortcuts.filter(query: "全部有附件").contains { $0.id == "copy-all-attachment-pending" })
    }

    func exportAllAttachmentPendingShortcut() throws {
        // ⌃⌥⌘⇧A 导出全部有附件待确认清单为
        // Markdown 文件：只有没带附件的卡时没有可
        // 导的、菜单项禁用；甲乙各有一张带了附件
        // 的时，导出的就是复制全部有附件待确认清单
        // 同一份 Markdown，两张都在，默认文件名带
        // 日期。快捷键已登记，敲“导出全部有附件”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没带附件的", brief: "纯口令派单"))
        try check(store.allAttachmentPendingMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲带了截图的", brief: "照截图改登录页",
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙带了日志的", brief: "看日志查崩溃",
                                 attachments: [RelayAttachment(name: "崩溃日志.txt", isImage: false)]))
        try check(store.attachmentCardTotal == 2)
        let markdown = try require(store.allAttachmentPendingMarkdown)
        try check(markdown.contains("甲带了截图的"))
        try check(markdown.contains("乙带了日志的"))
        try check(!markdown.contains("甲没带附件的"))
        try check(ConversationExport.filename(base: "有附件待确认清单", fileExtension: "md")
            .hasPrefix("有附件待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-attachment-pending" && $0.keys == "⌃⌥⌘⇧A" })
        try check(KeyboardShortcuts.filter(query: "导出全部有附件").contains { $0.id == "export-all-attachment-pending" })
    }

    func copyProjectAttachmentPendingShortcut() throws {
        // ⌃⌥⌘C 复制当前项目有附件待确认清单：没建
        // 项目、或本项目只有没带附件和附件空数组的
        // 卡时没有可复制的、菜单项禁用；甲乙各有一
        // 张带了附件的、甲还有一张没带附件和一张附
        // 件空数组的时，站在甲只抄甲带了附件的那
        // 张。快捷键已登记，敲“当前项目有附件”能
        // 查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectAttachmentPendingCount == 0)
        try check(store.currentProjectAttachmentPendingMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没带附件的", brief: "纯口令派单"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲附件空数组的", brief: "附件被摘掉了",
                                 attachments: []))
        try check(store.currentProjectAttachmentPendingMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲带了截图的", brief: "照截图改登录页",
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙带了日志的", brief: "看日志查崩溃",
                                 attachments: [RelayAttachment(name: "崩溃日志.txt", isImage: false)]))
        store.selectProject(projectA.id)
        try check(store.currentProjectAttachmentPendingCount == 1)
        let markdown = try require(store.currentProjectAttachmentPendingMarkdown)
        try check(markdown.contains("甲带了截图的"))
        try check(!markdown.contains("乙带了日志的"))
        try check(!markdown.contains("甲没带附件的"))
        try check(!markdown.contains("甲附件空数组的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-attachment-pending" && $0.keys == "⌃⌥⌘C" })
        try check(KeyboardShortcuts.filter(query: "当前项目有附件").contains { $0.id == "copy-project-attachment-pending" })
    }

    func exportProjectAttachmentPendingShortcut() throws {
        // ⌃⌥⌘⇧C 导出当前项目有附件待确认清单为
        // Markdown 文件：本项目只有没带附件的卡时
        // 没有可导的、菜单项禁用；甲乙各有一张带了
        // 附件的时，站在甲导出的就是复制当前项目有
        // 附件待确认清单同一份 Markdown，只含甲带
        // 了附件的那张，默认文件名带日期。快捷键已
        // 登记，敲“导出当前项目有附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没带附件的", brief: "纯口令派单"))
        try check(store.currentProjectAttachmentPendingMarkdown == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲带了截图的", brief: "照截图改登录页",
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙带了日志的", brief: "看日志查崩溃",
                                 attachments: [RelayAttachment(name: "崩溃日志.txt", isImage: false)]))
        store.selectProject(projectA.id)
        try check(store.currentProjectAttachmentPendingCount == 1)
        let markdown = try require(store.currentProjectAttachmentPendingMarkdown)
        try check(markdown.contains("甲带了截图的"))
        try check(!markdown.contains("乙带了日志的"))
        try check(!markdown.contains("甲没带附件的"))
        try check(ConversationExport.filename(base: "有附件待确认清单", fileExtension: "md")
            .hasPrefix("有附件待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-attachment-pending" && $0.keys == "⌃⌥⌘⇧C" })
        try check(KeyboardShortcuts.filter(query: "导出当前项目有附件").contains { $0.id == "export-project-attachment-pending" })
    }

    func copyRoleAttachmentPendingShortcut() throws {
        // ⌃⌥⌘D 复制当前分支有附件待确认清单：没建
        // 项目、或派给这一支的只有没带附件和附件空
        // 数组的卡时没有可复制的、菜单项禁用；派给
        // 开发和测试各一张带了附件的、开发还有一张
        // 没带附件和一张附件空数组的时，站在开发只
        // 抄派给开发带了附件的那张。快捷键已登记，
        // 敲“当前分支有附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRoleAttachmentPendingCount == 0)
        try check(store.currentRoleAttachmentPendingMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发没带附件的", brief: "纯口令派单"))
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发附件空数组的", brief: "附件被摘掉了",
                                 attachments: []))
        store.selectRole(developer.id)
        try check(store.currentRoleAttachmentPendingMarkdown == nil)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发带了截图的", brief: "照截图改登录页",
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试带了日志的", brief: "看日志查崩溃",
                                 attachments: [RelayAttachment(name: "崩溃日志.txt", isImage: false)]))
        try check(store.currentRoleAttachmentPendingCount == 1)
        let markdown = try require(store.currentRoleAttachmentPendingMarkdown)
        try check(markdown.contains("开发带了截图的"))
        try check(!markdown.contains("测试带了日志的"))
        try check(!markdown.contains("开发没带附件的"))
        try check(!markdown.contains("开发附件空数组的"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-attachment-pending" && $0.keys == "⌃⌥⌘D" })
        try check(KeyboardShortcuts.filter(query: "当前分支有附件").contains { $0.id == "copy-role-attachment-pending" })
    }

    func exportRoleAttachmentPendingShortcut() throws {
        // ⌃⌥⌘⇧D 导出当前分支有附件待确认清单为
        // Markdown 文件：派给这一支的只有没带附件
        // 的卡时没有可导的、菜单项禁用；派给开发和
        // 测试各一张带了附件的时，站在开发导出的就
        // 是复制当前分支有附件待确认清单同一份
        // Markdown，只含派给开发带了附件的那张，
        // 默认文件名带日期。快捷键已登记，敲“导出
        // 当前分支有附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发没带附件的", brief: "纯口令派单"))
        store.selectRole(developer.id)
        try check(store.currentRoleAttachmentPendingMarkdown == nil)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "开发带了截图的", brief: "照截图改登录页",
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.saveCard(RelayCard(source: business.id, target: tester.id,
                                 title: "测试带了日志的", brief: "看日志查崩溃",
                                 attachments: [RelayAttachment(name: "崩溃日志.txt", isImage: false)]))
        try check(store.currentRoleAttachmentPendingCount == 1)
        let markdown = try require(store.currentRoleAttachmentPendingMarkdown)
        try check(markdown.contains("开发带了截图的"))
        try check(!markdown.contains("测试带了日志的"))
        try check(!markdown.contains("开发没带附件的"))
        try check(ConversationExport.filename(base: "有附件待确认清单", fileExtension: "md")
            .hasPrefix("有附件待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-role-attachment-pending" && $0.keys == "⌃⌥⌘⇧D" })
        try check(KeyboardShortcuts.filter(query: "导出当前分支有附件").contains { $0.id == "export-role-attachment-pending" })
    }

    func reviewNextAttachmentCardShortcut() throws {
        // ⌃⌥⌘E 审下一张有附件待确认卡：没建项目、
        // 或只有没带附件和附件是空数组的卡时没有落
        // 点、菜单项禁用；甲有一张放了两天带了截图
        // 的、乙有一张放了三天的时，先审乙放最久的
        // 那张并切到乙的开发。快捷键已登记，敲“下
        // 一张有附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextAttachmentCardTarget == nil)
        try check(!store.reviewNextAttachmentCard())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没带附件的", brief: "纯口令派单",
                                 created: Date().addingTimeInterval(-4 * 86400)))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲附件空数组的", brief: "附件丢了",
                                 created: Date().addingTimeInterval(-4 * 86400),
                                 attachments: []))
        try check(store.nextAttachmentCardTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲放了两天的", brief: "照截图改登录页",
                                 created: Date().addingTimeInterval(-2 * 86400),
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        let oldest = RelayCard(source: businessB.id, target: developerB.id,
                               title: "乙放了三天的", brief: "看日志查崩溃",
                               created: Date().addingTimeInterval(-3 * 86400),
                               attachments: [RelayAttachment(name: "崩溃日志.txt", isImage: false)])
        store.saveCard(oldest)
        store.selectProject(projectA.id)
        try check(store.attachmentCardTotal == 2)
        try check(store.reviewNextAttachmentCard())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.pendingCardJump == oldest.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-next-attachment-card" && $0.keys == "⌃⌥⌘E" })
        try check(KeyboardShortcuts.filter(query: "下一张有附件").contains { $0.id == "review-next-attachment-card" })
    }

    func reviewProjectNextAttachmentCardShortcut() throws {
        // ⌃⌥⌘⇧E 审本项目下一张有附件待确认卡：没
        // 建项目、或本项目只有没带附件和附件是空数
        // 组的卡时没有落点、菜单项禁用；乙有一张放
        // 了三天带了日志的、甲有一张放了两天的时，
        // 站在甲先审甲放最久的那张并切到甲的开发，
        // 别项目更老的卡不混进来。快捷键已登记，敲
        // “本项目下一张有附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectNextAttachmentCardTarget == nil)
        try check(!store.reviewNextAttachmentCardInCurrentProject())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没带附件的", brief: "纯口令派单",
                                 created: Date().addingTimeInterval(-4 * 86400)))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲附件空数组的", brief: "附件丢了",
                                 created: Date().addingTimeInterval(-4 * 86400),
                                 attachments: []))
        try check(store.currentProjectNextAttachmentCardTarget == nil)
        let oldest = RelayCard(source: businessA.id, target: developerA.id,
                               title: "甲放了两天的", brief: "照截图改登录页",
                               created: Date().addingTimeInterval(-2 * 86400),
                               attachments: [RelayAttachment(name: "登录页.png", isImage: true)])
        store.saveCard(oldest)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了三天的", brief: "看日志查崩溃",
                                 created: Date().addingTimeInterval(-3 * 86400),
                                 attachments: [RelayAttachment(name: "崩溃日志.txt", isImage: false)]))
        store.selectProject(projectA.id)
        try check(store.currentProjectAttachmentPendingCount == 1)
        try check(store.reviewNextAttachmentCardInCurrentProject())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.pendingCardJump == oldest.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-project-next-attachment-card" && $0.keys == "⌃⌥⌘⇧E" })
        try check(KeyboardShortcuts.filter(query: "本项目下一张有附件").contains { $0.id == "review-project-next-attachment-card" })
    }

    func jumpNextNotedRoleShortcut() throws {
        // ⌃⌥⌘J 跳下一个有备注待确认卡的分支：没有
        // 卡、或只有没写备注和备注只有空白的卡时没
        // 有落点、菜单项禁用；两个项目各有一支写了
        // 备注的卡时，下一个先到本项目的开发，再下
        // 一个绕回别项目的开发。快捷键已登记，敲
        // “有备注待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextNotedRoleTarget == nil)
        try check(!store.jumpToNextNotedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写备注的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲备注空白的", brief: "写了等于没写",
                                 note: "   "))
        try check(store.nextNotedRoleTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲写了备注的", brief: "等接口定版",
                                 note: "等后端接口定版再确认"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙写了备注的", brief: "要跟产品对一下",
                                 note: "先跟产品对口径"))
        // 当前在乙的主业务：下一个先到乙的开发，再
        // 下一个绕回甲的开发。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextNotedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextNotedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-noted-role" && $0.keys == "⌃⌥⌘J" })
        try check(KeyboardShortcuts.filter(query: "有备注待确认").contains { $0.id == "next-noted-role" })
    }

    func jumpPreviousNotedRoleShortcut() throws {
        // ⌃⌥⌘⇧J 跳上一个有备注待确认卡的分支：没
        // 有卡、或只有没写备注的卡时没有落点、菜单
        // 项禁用；两个项目各有一支写了备注的卡时，
        // 从乙的开发上一个退回甲的开发，再上一个绕
        // 回乙的开发。快捷键已登记，敲“上一个有备
        // 注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousNotedRoleTarget == nil)
        try check(!store.jumpToPreviousNotedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写备注的", brief: "先派了再说"))
        try check(store.previousNotedRoleTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲写了备注的", brief: "等接口定版",
                                 note: "等后端接口定版再确认"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙写了备注的", brief: "要跟产品对一下",
                                 note: "先跟产品对口径"))
        store.selectRole(developerB.id)
        try check(store.jumpToPreviousNotedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousNotedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-noted-role" && $0.keys == "⌃⌥⌘⇧J" })
        try check(KeyboardShortcuts.filter(query: "上一个有备注").contains { $0.id == "prev-noted-role" })
    }

    func jumpNextUncheckedRoleShortcut() throws {
        // ⌃⌥⌘K 跳下一个验收未完成卡的分支：没有
        // 卡、或只有没写验收和全勾完的卡时没有落
        // 点、菜单项禁用；两个项目各有一支验收没勾
        // 完的卡时，下一个先到本项目的开发，再下一
        // 个绕回别项目的开发。快捷键已登记，敲“验
        // 收未完成卡的分支”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextUncheckedRoleTarget == nil)
        try check(!store.jumpToNextUncheckedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写验收的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲全勾完的", brief: "验收都过了",
                                 acceptance: "- 能登录", checkedAcceptance: [0]))
        try check(store.nextUncheckedRoleTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没勾完的", brief: "还差一条",
                                 acceptance: "- 能登录\n- 能退出", checkedAcceptance: [0]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙没勾完的", brief: "一条都没勾",
                                 acceptance: "- 能支付"))
        // 当前在乙的主业务：下一个先到乙的开发，再
        // 下一个绕回甲的开发。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextUncheckedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextUncheckedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-unchecked-role" && $0.keys == "⌃⌥⌘K" })
        try check(KeyboardShortcuts.filter(query: "验收未完成卡的分支").contains { $0.id == "next-unchecked-role" })
    }

    func jumpPreviousUncheckedRoleShortcut() throws {
        // ⌃⌥⌘⇧K 跳上一个验收未完成卡的分支：没有
        // 卡、或只有没写验收的卡时没有落点、菜单
        // 项禁用；两个项目各有一支验收没勾完的卡
        // 时，从乙的开发上一个退回甲的开发，再上一
        // 个绕回乙的开发。快捷键已登记，敲“上一个
        // 验收未完成”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousUncheckedRoleTarget == nil)
        try check(!store.jumpToPreviousUncheckedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写验收的", brief: "先派了再说"))
        try check(store.previousUncheckedRoleTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没勾完的", brief: "还差一条",
                                 acceptance: "- 能登录\n- 能退出", checkedAcceptance: [0]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙没勾完的", brief: "一条都没勾",
                                 acceptance: "- 能支付"))
        store.selectRole(developerB.id)
        try check(store.jumpToPreviousUncheckedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousUncheckedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-unchecked-role" && $0.keys == "⌃⌥⌘⇧K" })
        try check(KeyboardShortcuts.filter(query: "上一个验收未完成").contains { $0.id == "prev-unchecked-role" })
    }

    func jumpNextAttachmentPendingRoleShortcut() throws {
        // ⌃⌥⌘L 跳下一个有附件待确认卡的分支：没有
        // 卡、或只有没带附件和附件空数组的卡时没
        // 有落点、菜单项禁用；两个项目各有一支带
        // 了附件的卡时，下一个先到本项目的开发，
        // 再下一个绕回别项目的开发。快捷键已登
        // 记，敲“有附件待确认卡的分支”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextAttachmentPendingRoleTarget == nil)
        try check(!store.jumpToNextAttachmentPendingRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没带附件的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲附件空数组的", brief: "写了等于没写",
                                 attachments: []))
        try check(store.nextAttachmentPendingRoleTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲带了截图的", brief: "照着图改",
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙带了日志的", brief: "看日志定位",
                                 attachments: [RelayAttachment(name: "日志.txt", isImage: false)]))
        // 当前在乙的主业务：下一个先到乙的开发，再
        // 下一个绕回甲的开发。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextAttachmentPendingRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextAttachmentPendingRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-attachment-pending-role" && $0.keys == "⌃⌥⌘L" })
        try check(KeyboardShortcuts.filter(query: "有附件待确认卡的分支").contains { $0.id == "next-attachment-pending-role" })
    }

    func jumpPreviousAttachmentPendingRoleShortcut() throws {
        // ⌃⌥⌘⇧L 跳上一个有附件待确认卡的分支：没
        // 有卡、或只有没带附件和附件空数组的卡时
        // 没有落点、菜单项禁用；两个项目各有一支
        // 带了附件的卡时，从乙的开发上一个退回甲
        // 的开发，再上一个绕回乙的开发。快捷键已
        // 登记，敲“上一个有附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousAttachmentPendingRoleTarget == nil)
        try check(!store.jumpToPreviousAttachmentPendingRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没带附件的", brief: "先派了再说"))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲附件空数组的", brief: "写了等于没写",
                                 attachments: []))
        try check(store.previousAttachmentPendingRoleTarget == nil)
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲带了截图的", brief: "照着图改",
                                 attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙带了日志的", brief: "看日志定位",
                                 attachments: [RelayAttachment(name: "日志.txt", isImage: false)]))
        store.selectRole(developerB.id)
        try check(store.jumpToPreviousAttachmentPendingRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousAttachmentPendingRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-attachment-pending-role" && $0.keys == "⌃⌥⌘⇧L" })
        try check(KeyboardShortcuts.filter(query: "上一个有附件").contains { $0.id == "prev-attachment-pending-role" })
    }

    func jumpNextPinnedRoleShortcut() throws {
        // ⌃⌥⌘M 跳下一个置顶分支：没置顶任何分支时
        // 没有落点、菜单项禁用；两个项目各置顶一
        // 支开发时，从乙的主业务下一个绕回甲的开
        // 发，再下一个到乙的开发（置顶的排在本项
        // 目段最前）。快捷键已登记，敲“下一个置顶”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextPinnedRoleTarget == nil)
        try check(!store.jumpToNextPinnedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.togglePin(developerA.id)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.togglePin(developerB.id)
        // 当前在乙的主业务：摊平顺序里置顶的开发排
        // 在各项目段最前，下一个绕回甲的开发，再下
        // 一个到乙的开发。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextPinnedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToNextPinnedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-pinned-role" && $0.keys == "⌃⌥⌘M" })
        try check(KeyboardShortcuts.filter(query: "下一个置顶").contains { $0.id == "next-pinned-role" })
    }

    func jumpPreviousPinnedRoleShortcut() throws {
        // ⌃⌥⌘⇧M 跳上一个置顶分支：没置顶任何分支
        // 时没有落点、菜单项禁用；两个项目各置顶
        // 一支开发时，从乙的开发上一个退回甲的开
        // 发，再上一个绕回乙的开发。快捷键已登
        // 记，敲“上一个置顶”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousPinnedRoleTarget == nil)
        try check(!store.jumpToPreviousPinnedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.togglePin(developerA.id)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.togglePin(developerB.id)
        store.selectRole(developerB.id)
        try check(store.jumpToPreviousPinnedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousPinnedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-pinned-role" && $0.keys == "⌃⌥⌘⇧M" })
        try check(KeyboardShortcuts.filter(query: "上一个置顶").contains { $0.id == "prev-pinned-role" })
    }

    func jumpNextArchivedRoleShortcut() throws {
        // ⌃⌥⌘O 跳下一个已归档分支：没归档任何分支
        // 时没有落点、菜单项禁用；两个项目各归档
        // 一支开发时，从乙的主业务下一个先到乙的
        // 开发，再下一个绕回甲的开发。快捷键已登记，
        // 敲“下一个已归档”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextArchivedRoleTarget == nil)
        try check(!store.jumpToNextArchivedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        try check(store.archiveRole(developerA.id))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        try check(store.archiveRole(developerB.id))
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextArchivedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextArchivedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-archived-role" && $0.keys == "⌃⌥⌘O" })
        try check(KeyboardShortcuts.filter(query: "下一个已归档").contains { $0.id == "next-archived-role" })
    }

    func jumpPreviousArchivedRoleShortcut() throws {
        // ⌃⌥⌘⇧O 跳上一个已归档分支：没归档任何分
        // 支时没有落点、菜单项禁用；两个项目各归
        // 档一支开发时，从乙的开发上一个退回甲的
        // 开发，再上一个绕回乙的开发。快捷键已登
        // 记，敲“上一个已归档”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousArchivedRoleTarget == nil)
        try check(!store.jumpToPreviousArchivedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        try check(store.archiveRole(developerA.id))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        try check(store.archiveRole(developerB.id))
        store.selectRole(developerB.id)
        try check(store.jumpToPreviousArchivedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousArchivedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-archived-role" && $0.keys == "⌃⌥⌘⇧O" })
        try check(KeyboardShortcuts.filter(query: "上一个已归档").contains { $0.id == "prev-archived-role" })
    }

    func jumpNextBranchNoteRoleShortcut() throws {
        // ⌃⌥⌘R 跳下一个有分支备注的分支：没写备
        // 注、或备注只有空白时没有落点、菜单项禁
        // 用；两个项目各有一支开发写了备注时，从
        // 乙的主业务下一个先到乙的开发，再下一个
        // 绕回甲的开发。快捷键已登记，敲“下一个有分
        // 支备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextBranchNoteRoleTarget == nil)
        try check(!store.jumpToNextBranchNoteRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        var testerA = try require(projectA.roles.first { $0.kind == .tester })
        testerA.note = "   "
        try check(store.saveRole(testerA))
        try check(store.nextBranchNoteRoleTarget == nil)
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.note = "负责登录模块"
        try check(store.saveRole(developerA))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        var developerB = try require(projectB.roles.first { $0.kind == .developer })
        developerB.note = "负责支付模块"
        try check(store.saveRole(developerB))
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextBranchNoteRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextBranchNoteRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-branch-note-role" && $0.keys == "⌃⌥⌘R" })
        try check(KeyboardShortcuts.filter(query: "下一个有分支备注").contains { $0.id == "next-branch-note-role" })
    }

    func jumpPreviousBranchNoteRoleShortcut() throws {
        // ⌃⌥⌘⇧R 跳上一个有分支备注的分支：没写备
        // 注时没有落点、菜单项禁用；两个项目各有
        // 一支开发写了备注时，从乙的开发上一个退
        // 回甲的开发，再上一个绕回乙的开发。快捷
        // 键已登记，敲“上一个有分支备注”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousBranchNoteRoleTarget == nil)
        try check(!store.jumpToPreviousBranchNoteRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.note = "负责登录模块"
        try check(store.saveRole(developerA))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        var developerB = try require(projectB.roles.first { $0.kind == .developer })
        developerB.note = "负责支付模块"
        try check(store.saveRole(developerB))
        store.selectRole(developerB.id)
        try check(store.jumpToPreviousBranchNoteRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousBranchNoteRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-branch-note-role" && $0.keys == "⌃⌥⌘⇧R" })
        try check(KeyboardShortcuts.filter(query: "上一个有分支备注").contains { $0.id == "prev-branch-note-role" })
    }

    func jumpNextCancelledRoleShortcut() async throws {
        // ⌃⌥⌘S 跳下一个有已中止消息的分支：没有中
        // 止过时没有落点、菜单项禁用；两个项目的
        // 主业务各中止过一轮时，从乙的主业务下一
        // 个绕回甲的主业务，再下一个回到乙的主业
        // 务（当前这支有已中止也不原地打转）。快捷
        // 键已登记，敲“下一个有已中止”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, context in
            context.progress(AgentProgress(text: "写到一半", activity: []))
            for _ in 0..<200 {
                if context.cancellation.isCancelled { throw CancellationError() }
                try await Task.sleep(for: .milliseconds(10))
            }
            return AgentReply(text: "完整回复")
        }
        try check(store.nextCancelledRoleTarget == nil)
        try check(!store.jumpToNextCancelledRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲慢慢写"))
        for _ in 0..<100 {
            if store.streamingText[businessA.id] == "写到一半" { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.streamingText[businessA.id] == "写到一半")
        store.cancelTurn(for: businessA.id)
        try await waitForTurns(store)
        try check(store.role?.messages.last?.cancelled == true)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙慢慢写"))
        for _ in 0..<100 {
            if store.streamingText[businessB.id] == "写到一半" { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.streamingText[businessB.id] == "写到一半")
        store.cancelTurn(for: businessB.id)
        try await waitForTurns(store)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextCancelledRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToNextCancelledRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-cancelled-role" && $0.keys == "⌃⌥⌘S" })
        try check(KeyboardShortcuts.filter(query: "下一个有已中止").contains { $0.id == "next-cancelled-role" })
    }

    func jumpPreviousCancelledRoleShortcut() async throws {
        // ⌃⌥⌘⇧S 跳上一个有已中止消息的分支：没有
        // 中止过时没有落点、菜单项禁用；两个项目
        // 的主业务各中止过一轮时，从乙的主业务上
        // 一个退回甲的主业务，再上一个绕回乙的主
        // 业务（当前这支有已中止也不原地打转）。快
        // 捷键已登记，敲“上一个有已中止”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, context in
            context.progress(AgentProgress(text: "写到一半", activity: []))
            for _ in 0..<200 {
                if context.cancellation.isCancelled { throw CancellationError() }
                try await Task.sleep(for: .milliseconds(10))
            }
            return AgentReply(text: "完整回复")
        }
        try check(store.previousCancelledRoleTarget == nil)
        try check(!store.jumpToPreviousCancelledRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲慢慢写"))
        for _ in 0..<100 {
            if store.streamingText[businessA.id] == "写到一半" { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.streamingText[businessA.id] == "写到一半")
        store.cancelTurn(for: businessA.id)
        try await waitForTurns(store)
        try check(store.role?.messages.last?.cancelled == true)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙慢慢写"))
        for _ in 0..<100 {
            if store.streamingText[businessB.id] == "写到一半" { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.streamingText[businessB.id] == "写到一半")
        store.cancelTurn(for: businessB.id)
        try await waitForTurns(store)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousCancelledRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToPreviousCancelledRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-cancelled-role" && $0.keys == "⌃⌥⌘⇧S" })
        try check(KeyboardShortcuts.filter(query: "上一个有已中止").contains { $0.id == "prev-cancelled-role" })
    }

    func jumpNextBoundSessionRoleShortcut() throws {
        // ⌃⌥⌘T 跳下一个已绑会话的分支：没绑会话、
        // 或会话 ID 只有空白时没有落点、菜单项禁
        // 用；两个项目各有一支开发绑了会话时，从
        // 乙的主业务下一个先到乙的开发，再下一个
        // 绕回甲的开发。快捷键已登记，敲“下一个已
        // 绑会话”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextBoundSessionRoleTarget == nil)
        try check(!store.jumpToNextBoundSessionRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        try check(!store.bindSession("   ", for: developerA.id))
        try check(store.nextBoundSessionRoleTarget == nil)
        try check(store.bindSession("session-a", for: developerA.id))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        try check(store.bindSession("session-b", for: developerB.id))
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextBoundSessionRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextBoundSessionRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-bound-session-role" && $0.keys == "⌃⌥⌘T" })
        try check(KeyboardShortcuts.filter(query: "下一个已绑会话").contains { $0.id == "next-bound-session-role" })
    }

    func jumpPreviousBoundSessionRoleShortcut() throws {
        // ⌃⌥⌘⇧T 跳上一个已绑会话的分支：没绑会话
        // 时没有落点、菜单项禁用；两个项目各有一
        // 支开发绑了会话时，从乙的开发上一个退回
        // 甲的开发，再上一个绕回乙的开发。快捷键
        // 已登记，敲“上一个已绑会话”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousBoundSessionRoleTarget == nil)
        try check(!store.jumpToPreviousBoundSessionRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        try check(store.bindSession("session-a", for: developerA.id))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        try check(store.bindSession("session-b", for: developerB.id))
        store.selectRole(developerB.id)
        try check(store.jumpToPreviousBoundSessionRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousBoundSessionRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-bound-session-role" && $0.keys == "⌃⌥⌘⇧T" })
        try check(KeyboardShortcuts.filter(query: "上一个已绑会话").contains { $0.id == "prev-bound-session-role" })
    }

    func jumpNextQueuedRoleShortcut() async throws {
        // ⌃⌥⌘U 跳下一个有排队消息的分支：一条都
        // 没排时没有落点、菜单项禁用；两个项目的
        // 主业务都排了一句时，从乙的主业务下一个
        // 绕回甲的主业务，再下一个回到乙的主业务
        // （当前这支排了也不原地打转）。快捷键已登
        // 记，敲“下一个有排队”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, context in
            for _ in 0..<300 {
                if context.cancellation.isCancelled { throw CancellationError() }
                try await Task.sleep(for: .milliseconds(10))
            }
            return AgentReply(text: "完整回复")
        }
        try check(store.nextQueuedRoleTarget == nil)
        try check(!store.jumpToNextQueuedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲第一句"))
        try check(store.send("甲排队的一句"))
        try check(store.queuedCount(for: businessA.id) == 1)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙第一句"))
        try check(store.send("乙排队的一句"))
        try check(store.queuedCount(for: businessB.id) == 1)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextQueuedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToNextQueuedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-queued-role" && $0.keys == "⌃⌥⌘U" })
        try check(KeyboardShortcuts.filter(query: "下一个有排队").contains { $0.id == "next-queued-role" })
        store.clearQueue(for: businessA.id)
        store.clearQueue(for: businessB.id)
        store.cancelTurn(for: businessA.id)
        store.cancelTurn(for: businessB.id)
        try await waitForTurns(store)
        store.selectProject(projectA.id)
        try await waitForTurns(store)
    }

    func jumpPreviousQueuedRoleShortcut() async throws {
        // ⌃⌥⌘⇧U 跳上一个有排队消息的分支：一条都
        // 没排时没有落点、菜单项禁用；两个项目的
        // 主业务都排了一句时，从乙的主业务上一个
        // 退回甲的主业务，再上一个绕回乙的主业务
        // （当前这支排了也不原地打转）。快捷键已登
        // 记，敲“上一个有排队”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, context in
            for _ in 0..<300 {
                if context.cancellation.isCancelled { throw CancellationError() }
                try await Task.sleep(for: .milliseconds(10))
            }
            return AgentReply(text: "完整回复")
        }
        try check(store.previousQueuedRoleTarget == nil)
        try check(!store.jumpToPreviousQueuedRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲第一句"))
        try check(store.send("甲排队的一句"))
        try check(store.queuedCount(for: businessA.id) == 1)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙第一句"))
        try check(store.send("乙排队的一句"))
        try check(store.queuedCount(for: businessB.id) == 1)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousQueuedRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToPreviousQueuedRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-queued-role" && $0.keys == "⌃⌥⌘⇧U" })
        try check(KeyboardShortcuts.filter(query: "上一个有排队").contains { $0.id == "prev-queued-role" })
        store.clearQueue(for: businessA.id)
        store.clearQueue(for: businessB.id)
        store.cancelTurn(for: businessA.id)
        store.cancelTurn(for: businessB.id)
        try await waitForTurns(store)
        store.selectProject(projectA.id)
        try await waitForTurns(store)
    }

    func jumpNextFailedTurnRoleShortcut() async throws {
        // ⌃⌥⌘V 跳下一个最近一轮失败的分支：一轮都
        // 没失败过时没有落点、菜单项禁用；两个项
        // 目的主业务最近一轮都失败时，从乙的主业
        // 务下一个绕回甲的主业务，再下一个回到乙
        // 的主业务（当前这支失败了也不原地打转）。
        // 快捷键已登记，敲“下一个最近一轮失败”能
        // 查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            throw RelayError("模拟失败。")
        }
        try check(store.nextFailedTurnRoleTarget == nil)
        try check(!store.jumpToNextFailedTurnRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲跑一轮"))
        try await waitForTurns(store)
        try check(store.project?.role(businessA.id)?.recentTurns.last?.outcome == .failed)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙跑一轮"))
        try await waitForTurns(store)
        try check(store.project?.role(businessB.id)?.recentTurns.last?.outcome == .failed)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextFailedTurnRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToNextFailedTurnRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-failed-turn-role" && $0.keys == "⌃⌥⌘V" })
        try check(KeyboardShortcuts.filter(query: "下一个最近一轮失败").contains { $0.id == "next-failed-turn-role" })
    }

    func jumpPreviousFailedTurnRoleShortcut() async throws {
        // ⌃⌥⌘⇧V 跳上一个最近一轮失败的分支：一轮
        // 都没失败过时没有落点、菜单项禁用；两个
        // 项目的主业务最近一轮都失败时，从乙的主
        // 业务上一个退回甲的主业务，再上一个绕回
        // 乙的主业务（当前这支失败了也不原地打
        // 转）。快捷键已登记，敲“上一个最近一轮
        // 失败”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            throw RelayError("模拟失败。")
        }
        try check(store.previousFailedTurnRoleTarget == nil)
        try check(!store.jumpToPreviousFailedTurnRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲跑一轮"))
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙跑一轮"))
        try await waitForTurns(store)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousFailedTurnRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToPreviousFailedTurnRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-failed-turn-role" && $0.keys == "⌃⌥⌘⇧V" })
        try check(KeyboardShortcuts.filter(query: "上一个最近一轮失败").contains { $0.id == "prev-failed-turn-role" })
    }

    func jumpNextRequirementRoleShortcut() throws {
        // ⌃⌥⌘W 跳下一个子需求分支：没有子需求分支
        // 时没有落点、菜单项禁用；两个项目各有一
        // 支子需求时，从乙的主业务下一个先到乙的
        // 子需求，再下一个绕回甲的子需求。快捷键
        // 已登记，敲“下一个子需求”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextRequirementRoleTarget == nil)
        try check(!store.jumpToNextRequirementRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        store.addRole(kind: .requirement, name: "甲子需求")
        let requirementA = try require(store.role)
        try check(requirementA.kind == .requirement)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        store.addRole(kind: .requirement, name: "乙子需求")
        let requirementB = try require(store.role)
        store.selectRole(businessB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextRequirementRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == requirementB.id)
        try check(store.jumpToNextRequirementRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == requirementA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-requirement-role" && $0.keys == "⌃⌥⌘W" })
        try check(KeyboardShortcuts.filter(query: "下一个子需求").contains { $0.id == "next-requirement-role" })
    }

    func jumpPreviousRequirementRoleShortcut() throws {
        // ⌃⌥⌘⇧W 跳上一个子需求分支：没有子需求分
        // 支时没有落点、菜单项禁用；两个项目各有
        // 一支子需求时，从乙的子需求上一个退回甲
        // 的子需求，再上一个绕回乙的子需求。快捷
        // 键已登记，敲“上一个子需求”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousRequirementRoleTarget == nil)
        try check(!store.jumpToPreviousRequirementRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        store.addRole(kind: .requirement, name: "甲子需求")
        let requirementA = try require(store.role)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        store.addRole(kind: .requirement, name: "乙子需求")
        let requirementB = try require(store.role)
        try check(store.selectedRoleID == requirementB.id)
        try check(store.jumpToPreviousRequirementRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == requirementA.id)
        try check(store.jumpToPreviousRequirementRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == requirementB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-requirement-role" && $0.keys == "⌃⌥⌘⇧W" })
        try check(KeyboardShortcuts.filter(query: "上一个子需求").contains { $0.id == "prev-requirement-role" })
    }

    func jumpNextEmptyConversationRoleShortcut() async throws {
        // ⌃⌥⌘X 跳下一个空对话分支：没建项目时没有
        // 落点、菜单项禁用；甲三支都聊过、乙只有
        // 主业务聊过时，从乙的主业务下一个先到乙
        // 的开发，再下一个到乙的测试，再下一个绕
        // 回乙的开发。快捷键已登记，敲“下一个空对
        // 话”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextEmptyConversationRoleTarget == nil)
        try check(!store.jumpToNextEmptyConversationRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        for role in projectA.roles {
            store.selectRole(role.id)
            try check(store.send("甲聊一句"))
            try await waitForTurns(store)
        }
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        try check(store.send("乙聊一句"))
        try await waitForTurns(store)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextEmptyConversationRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextEmptyConversationRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == testerB.id)
        try check(store.jumpToNextEmptyConversationRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-empty-conversation-role" && $0.keys == "⌃⌥⌘X" })
        try check(KeyboardShortcuts.filter(query: "下一个空对话").contains { $0.id == "next-empty-conversation-role" })
    }

    func jumpPreviousEmptyConversationRoleShortcut() async throws {
        // ⌃⌥⌘⇧X 跳上一个空对话分支：没建项目时没
        // 有落点、菜单项禁用；甲三支都聊过、乙只
        // 有主业务聊过时，从乙的测试上一个退回乙
        // 的开发，再上一个绕回乙的测试。快捷键已
        // 登记，敲“上一个空对话”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousEmptyConversationRoleTarget == nil)
        try check(!store.jumpToPreviousEmptyConversationRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        for role in projectA.roles {
            store.selectRole(role.id)
            try check(store.send("甲聊一句"))
            try await waitForTurns(store)
        }
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        try check(store.send("乙聊一句"))
        try await waitForTurns(store)
        store.selectRole(testerB.id)
        try check(store.selectedRoleID == testerB.id)
        try check(store.jumpToPreviousEmptyConversationRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToPreviousEmptyConversationRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == testerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-empty-conversation-role" && $0.keys == "⌃⌥⌘⇧X" })
        try check(KeyboardShortcuts.filter(query: "上一个空对话").contains { $0.id == "prev-empty-conversation-role" })
    }

    func jumpNextDeveloperRoleShortcut() throws {
        // ⌃⌥⌘Y 跳下一个开发分支：没建项目时没有落
        // 点、菜单项禁用；两个项目各有一支开发时，
        // 从乙的主业务下一个先到乙的开发，再下一
        // 个绕回甲的开发。快捷键已登记，敲“下一个
        // 开发”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextDeveloperRoleTarget == nil)
        try check(!store.jumpToNextDeveloperRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextDeveloperRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextDeveloperRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-developer-role" && $0.keys == "⌃⌥⌘Y" })
        try check(KeyboardShortcuts.filter(query: "下一个开发").contains { $0.id == "next-developer-role" })
    }

    func jumpPreviousDeveloperRoleShortcut() throws {
        // ⌃⌥⌘⇧Y 跳上一个开发分支：没建项目时没有
        // 落点、菜单项禁用；两个项目各有一支开发
        // 时，从乙的开发上一个退回甲的开发，再上
        // 一个绕回乙的开发。快捷键已登记，敲“上一
        // 个开发”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousDeveloperRoleTarget == nil)
        try check(!store.jumpToPreviousDeveloperRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.selectRole(developerB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToPreviousDeveloperRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousDeveloperRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-developer-role" && $0.keys == "⌃⌥⌘⇧Y" })
        try check(KeyboardShortcuts.filter(query: "上一个开发").contains { $0.id == "prev-developer-role" })
    }

    func jumpNextTesterRoleShortcut() throws {
        // ⌃⌥⌘Z 跳下一个测试分支：没建项目时没有落
        // 点、菜单项禁用；两个项目各有一支测试时，
        // 从乙的主业务下一个先到乙的测试，再下一
        // 个绕回甲的测试。快捷键已登记，敲“下一个
        // 测试”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextTesterRoleTarget == nil)
        try check(!store.jumpToNextTesterRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let testerA = try require(projectA.roles.first { $0.kind == .tester })
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextTesterRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == testerB.id)
        try check(store.jumpToNextTesterRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == testerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-tester-role" && $0.keys == "⌃⌥⌘Z" })
        try check(KeyboardShortcuts.filter(query: "下一个测试").contains { $0.id == "next-tester-role" })
    }

    func jumpPreviousTesterRoleShortcut() throws {
        // ⌃⌥⌘⇧Z 跳上一个测试分支：没建项目时没有
        // 落点、菜单项禁用；两个项目各有一支测试
        // 时，从乙的测试上一个退回甲的测试，再上
        // 一个绕回乙的测试。快捷键已登记，敲“上一
        // 个测试”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousTesterRoleTarget == nil)
        try check(!store.jumpToPreviousTesterRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let testerA = try require(projectA.roles.first { $0.kind == .tester })
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        store.selectRole(testerB.id)
        try check(store.selectedRoleID == testerB.id)
        try check(store.jumpToPreviousTesterRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == testerA.id)
        try check(store.jumpToPreviousTesterRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == testerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-tester-role" && $0.keys == "⌃⌥⌘⇧Z" })
        try check(KeyboardShortcuts.filter(query: "上一个测试").contains { $0.id == "prev-tester-role" })
    }

    func jumpNextBusinessRoleShortcut() throws {
        // ⌃⌥⌘; 跳下一个主业务分支：没建项目时没有落点、菜单项禁用；
        // 两个项目各有一支主业务时，从乙的主业务下一个绕回甲的主业务，
        // 再下一个回到乙的主业务。快捷键已登记，敲“下一个主业务”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextBusinessRoleTarget == nil)
        try check(!store.jumpToNextBusinessRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextBusinessRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToNextBusinessRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-business-role" && $0.keys == "⌃⌥⌘;" })
        try check(KeyboardShortcuts.filter(query: "下一个主业务").contains { $0.id == "next-business-role" })
    }

    func jumpPreviousBusinessRoleShortcut() throws {
        // ⌃⌥⌘⇧; 跳上一个主业务分支：没建项目时没有落点、菜单项禁用；
        // 两个项目各有一支主业务时，从乙的主业务上一个退回甲的主业务，
        // 再上一个绕回乙的主业务。快捷键已登记，敲“上一个主业务”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousBusinessRoleTarget == nil)
        try check(!store.jumpToPreviousBusinessRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousBusinessRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToPreviousBusinessRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-business-role" && $0.keys == "⌃⌥⌘⇧;" })
        try check(KeyboardShortcuts.filter(query: "上一个主业务").contains { $0.id == "prev-business-role" })
    }

    func jumpNextFixerRoleShortcut() throws {
        // ⌃⌥⌘, 跳下一个改 Bug 分支：没有改 Bug 分支时没有落点、菜单项禁用；
        // 两个项目各有一支改 Bug 时，从乙的主业务下一个先到乙的改 Bug，
        // 再下一个绕回甲的改 Bug。快捷键已登记，敲“下一个改 Bug”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextFixerRoleTarget == nil)
        try check(!store.jumpToNextFixerRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        store.addRole(kind: .fixer, name: "甲改 Bug")
        let fixerA = try require(store.role)
        try check(fixerA.kind == .fixer)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        store.addRole(kind: .fixer, name: "乙改 Bug")
        let fixerB = try require(store.role)
        store.selectRole(businessB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextFixerRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == fixerB.id)
        try check(store.jumpToNextFixerRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == fixerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-fixer-role" && $0.keys == "⌃⌥⌘," })
        try check(KeyboardShortcuts.filter(query: "下一个改 Bug").contains { $0.id == "next-fixer-role" })
    }

    func jumpPreviousFixerRoleShortcut() throws {
        // ⌃⌥⌘⇧, 跳上一个改 Bug 分支：没有改 Bug 分支时没有落点、菜单项禁用；
        // 两个项目各有一支改 Bug 时，从乙的改 Bug 上一个退回甲的改 Bug，
        // 再上一个绕回乙的改 Bug。快捷键已登记，敲“上一个改 Bug”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousFixerRoleTarget == nil)
        try check(!store.jumpToPreviousFixerRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        store.addRole(kind: .fixer, name: "甲改 Bug")
        let fixerA = try require(store.role)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        store.addRole(kind: .fixer, name: "乙改 Bug")
        let fixerB = try require(store.role)
        try check(store.selectedRoleID == fixerB.id)
        try check(store.jumpToPreviousFixerRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == fixerA.id)
        try check(store.jumpToPreviousFixerRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == fixerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-fixer-role" && $0.keys == "⌃⌥⌘⇧," })
        try check(KeyboardShortcuts.filter(query: "上一个改 Bug").contains { $0.id == "prev-fixer-role" })
    }

    func jumpNextClaudeRoleShortcut() throws {
        // ⌃⌥⌘. 跳下一个 Claude 分支：没有分支用 Claude 时没有落点、菜单项禁用；
        // 两个项目的开发都切到 Claude 时，从乙的主业务下一个先到乙的开发，
        // 再下一个绕回甲的开发。快捷键已登记，敲“下一个 Claude”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextClaudeRoleTarget == nil)
        try check(!store.jumpToNextClaudeRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.provider = .claude
        try check(store.saveRole(developerA))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        var developerB = try require(projectB.roles.first { $0.kind == .developer })
        developerB.provider = .claude
        try check(store.saveRole(developerB))
        store.selectRole(businessB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextClaudeRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextClaudeRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-claude-role" && $0.keys == "⌃⌥⌘." })
        try check(KeyboardShortcuts.filter(query: "下一个 Claude").contains { $0.id == "next-claude-role" })
    }

    func jumpPreviousClaudeRoleShortcut() throws {
        // ⌃⌥⌘⇧. 跳上一个 Claude 分支：没有分支用 Claude 时没有落点、菜单项禁用；
        // 两个项目的开发都切到 Claude 时，从乙的主业务上一个先绕回甲的开发，
        // 再上一个退回乙的开发。快捷键已登记，敲“上一个 Claude”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousClaudeRoleTarget == nil)
        try check(!store.jumpToPreviousClaudeRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.provider = .claude
        try check(store.saveRole(developerA))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        var developerB = try require(projectB.roles.first { $0.kind == .developer })
        developerB.provider = .claude
        try check(store.saveRole(developerB))
        store.selectRole(businessB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousClaudeRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousClaudeRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-claude-role" && $0.keys == "⌃⌥⌘⇧." })
        try check(KeyboardShortcuts.filter(query: "上一个 Claude").contains { $0.id == "prev-claude-role" })
    }

    func jumpNextCodexRoleShortcut() throws {
        // ⌃⌥⌘/ 跳下一个 Codex 分支：没建项目时没有落点、菜单项禁用；
        // 两个项目的主业务和测试都切到 Claude、只有开发还用 Codex 时，
        // 从乙的主业务下一个先到乙的开发，再下一个绕回甲的开发。
        // 快捷键已登记，敲“下一个 Codex”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextCodexRoleTarget == nil)
        try check(!store.jumpToNextCodexRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        for kind in [RoleKind.business, .tester] {
            var role = try require(projectA.roles.first { $0.kind == kind })
            role.provider = .claude
            try check(store.saveRole(role))
        }
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        for kind in [RoleKind.business, .tester] {
            var role = try require(projectB.roles.first { $0.kind == kind })
            role.provider = .claude
            try check(store.saveRole(role))
        }
        store.selectRole(businessB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextCodexRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextCodexRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-codex-role" && $0.keys == "⌃⌥⌘/" })
        try check(KeyboardShortcuts.filter(query: "下一个 Codex").contains { $0.id == "next-codex-role" })
    }

    func jumpPreviousCodexRoleShortcut() throws {
        // ⌃⌥⌘⇧/ 跳上一个 Codex 分支：没建项目时没有落点、菜单项禁用；
        // 两个项目的主业务和测试都切到 Claude、只有开发还用 Codex 时，
        // 从乙的主业务上一个先绕回甲的开发，再上一个退回乙的开发。
        // 快捷键已登记，敲“上一个 Codex”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousCodexRoleTarget == nil)
        try check(!store.jumpToPreviousCodexRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        for kind in [RoleKind.business, .tester] {
            var role = try require(projectA.roles.first { $0.kind == kind })
            role.provider = .claude
            try check(store.saveRole(role))
        }
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        for kind in [RoleKind.business, .tester] {
            var role = try require(projectB.roles.first { $0.kind == kind })
            role.provider = .claude
            try check(store.saveRole(role))
        }
        store.selectRole(businessB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousCodexRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousCodexRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-codex-role" && $0.keys == "⌃⌥⌘⇧/" })
        try check(KeyboardShortcuts.filter(query: "上一个 Codex").contains { $0.id == "prev-codex-role" })
    }

    func jumpNextCompatibleRoleShortcut() throws {
        // ⌃⌥⌘' 跳下一个自配模型分支：没有分支用自配模型时没有落点、菜单项禁用；
        // 两个项目的开发都切到自配模型时，从乙的主业务下一个先到乙的开发，
        // 再下一个绕回甲的开发。快捷键已登记，敲“下一个自配模型”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextCompatibleRoleTarget == nil)
        try check(!store.jumpToNextCompatibleRole())
        let connection = ModelConnection(name: "团队网关", endpoint: "https://example.com/v1",
                                         manualModels: ["test-model"], enabledModels: ["test-model"])
        try store.saveConnection(connection, key: "")
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.provider = .compatible
        developerA.modelConnectionID = connection.id
        developerA.model = "test-model"
        try check(store.saveRole(developerA))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        var developerB = try require(projectB.roles.first { $0.kind == .developer })
        developerB.provider = .compatible
        developerB.modelConnectionID = connection.id
        developerB.model = "test-model"
        try check(store.saveRole(developerB))
        store.selectRole(businessB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextCompatibleRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToNextCompatibleRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-compatible-role" && $0.keys == "⌃⌥⌘'" })
        try check(KeyboardShortcuts.filter(query: "下一个自配模型").contains { $0.id == "next-compatible-role" })
    }

    func jumpPreviousCompatibleRoleShortcut() throws {
        // ⌃⌥⌘⇧' 跳上一个自配模型分支：没有分支用自配模型时没有落点、菜单项禁用；
        // 两个项目的开发都切到自配模型时，从乙的主业务上一个先绕回甲的开发，
        // 再上一个退回乙的开发。快捷键已登记，敲“上一个自配模型”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.previousCompatibleRoleTarget == nil)
        try check(!store.jumpToPreviousCompatibleRole())
        let connection = ModelConnection(name: "团队网关", endpoint: "https://example.com/v1",
                                         manualModels: ["test-model"], enabledModels: ["test-model"])
        try store.saveConnection(connection, key: "")
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.provider = .compatible
        developerA.modelConnectionID = connection.id
        developerA.model = "test-model"
        try check(store.saveRole(developerA))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        var developerB = try require(projectB.roles.first { $0.kind == .developer })
        developerB.provider = .compatible
        developerB.modelConnectionID = connection.id
        developerB.model = "test-model"
        try check(store.saveRole(developerB))
        store.selectRole(businessB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousCompatibleRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousCompatibleRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-compatible-role" && $0.keys == "⌃⌥⌘⇧'" })
        try check(KeyboardShortcuts.filter(query: "上一个自配模型").contains { $0.id == "prev-compatible-role" })
    }






    func reviewProjectNextUncheckedAcceptanceCardShortcut() throws {
        // ⌃⌘⇧Z 审本项目下一张验收未完成卡：没建项
        // 目、或本项目只有没写验收和全勾完的卡时没
        // 有落点、菜单项禁用；乙有一张放了三天验收
        // 没勾完的、甲有一张放了两天的时，站在甲先
        // 审甲放最久的那张并切到甲的开发，别项目更
        // 老的卡不混进来。快捷键已登记，敲“本项目
        // 下一张验收未完成”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectNextUncheckedAcceptanceCardTarget == nil)
        try check(!store.reviewNextUncheckedAcceptanceCardInCurrentProject())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲没写验收的", brief: "先派了再说",
                                 created: Date().addingTimeInterval(-4 * 86400)))
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲全勾完的", brief: "验收都过了",
                                 acceptance: "登录成功跳首页",
                                 created: Date().addingTimeInterval(-4 * 86400),
                                 checkedAcceptance: [0]))
        try check(store.currentProjectNextUncheckedAcceptanceCardTarget == nil)
        let oldest = RelayCard(source: businessA.id, target: developerA.id,
                               title: "甲放了两天的", brief: "验收还没勾完",
                               acceptance: "登录成功跳首页\n密码错有提示",
                               created: Date().addingTimeInterval(-2 * 86400),
                               checkedAcceptance: [0])
        store.saveCard(oldest)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙放了三天的", brief: "验收也没勾完",
                                 acceptance: "列表能翻页",
                                 created: Date().addingTimeInterval(-3 * 86400)))
        store.selectProject(projectA.id)
        try check(store.currentProjectUncheckedAcceptanceCount == 1)
        try check(store.reviewNextUncheckedAcceptanceCardInCurrentProject())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.pendingCardJump == oldest.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-project-next-unchecked-acceptance-card" && $0.keys == "⌃⌘⇧Z" })
        try check(KeyboardShortcuts.filter(query: "本项目下一张验收未完成").contains { $0.id == "review-project-next-unchecked-acceptance-card" })
    }

    func exportProjectAttachmentsShortcut() async throws {
        // ⌃⌘⇧A 导出当前项目附件清单为 Markdown 文
        // 件：一个附件都没有时没有可导的、菜单项禁
        // 用；主业务和开发各发一个、测试没发时，导
        // 出的就是复制当前项目附件清单同一份
        // Markdown，一支一段、没附件的支不成段，默
        // 认文件名带日期。快捷键已登记，敲“导出当前
        // 项目附件”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectAttachmentsMarkdown == nil)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        try store.addAttachment(to: business.id) { try AttachmentDraft(name: "需求说明.pdf", data: Data("pdf".utf8)) }
        try check(store.send("看这份说明"))
        try await waitForTurns(store)
        store.selectRole(developer.id)
        try store.addAttachment(to: developer.id) { try AttachmentDraft(name: "登录页.png", data: Data("png".utf8)) }
        try check(store.send("照这个做"))
        try await waitForTurns(store)
        try check(store.currentProjectAttachmentCount == 2)
        let markdown = try require(store.currentProjectAttachmentsMarkdown)
        try check(markdown.contains("主业务 — 附件清单"))
        try check(markdown.contains("需求说明.pdf"))
        try check(markdown.contains("开发 — 附件清单"))
        try check(markdown.contains("登录页.png"))
        try check(!markdown.contains("测试 — 附件清单"))
        try check(ConversationExport.filename(base: "附件清单", fileExtension: "md")
            .hasPrefix("附件清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-attachments" && $0.keys == "⌃⌘⇧A" })
        try check(KeyboardShortcuts.filter(query: "导出当前项目附件").contains { $0.id == "export-project-attachments" })
    }

    func copyHandoffRecordsShortcut() throws {
        // ⌘⌥⇧[ 复制当前项目交接记录：没建项目、或一
        // 张卡都没有时没有可复制的、菜单项禁用；存了
        // 卡后给出的记录带标题、口令和路由，和导出全
        // 部交接记录同一份 Markdown。快捷键已登记，敲
        // “交接记录”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectHandoffMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectHandoffMarkdown == nil)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "实现登录", brief: "按 PRD 第一阶段实现登录表单",
                                 acceptance: "登录成功跳首页"))
        try check(store.handoffRecordCount == 1)
        let markdown = try require(store.currentProjectHandoffMarkdown)
        try check(markdown.contains("示例 — 交接记录"))
        try check(markdown.contains("实现登录"))
        try check(markdown.contains("按 PRD 第一阶段实现登录表单"))
        try check(markdown.contains("登录成功跳首页"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-handoff-records" && $0.keys == "⌘⌥⇧[" })
        try check(KeyboardShortcuts.filter(query: "交接记录").contains { $0.id == "copy-handoff-records" })
    }

    func copyAllHandoffRecordsShortcut() throws {
        // ⌃⌘H 复制全部项目交接记录：一张卡都没有时没
        // 有可复制的、菜单项禁用；两个项目各存一张、
        // 第三个项目没卡时，记录一个项目一段、两张
        // 都在，没卡的项目不成段。快捷键已登记，敲
        // “全部项目交接”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        let third = directory.appending(path: "third")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: third, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allProjectsHandoffCount == 0)
        try check(store.allProjectsHandoffMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allProjectsHandoffMarkdown == nil)
        var project = try require(store.project)
        var business = try require(project.business)
        var developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "甲的登录", brief: "实现甲的登录表单",
                                 acceptance: "甲登录成功跳首页"))
        store.addProject(name: "乙", directory: other.path)
        project = try require(store.project)
        business = try require(project.business)
        developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "乙的导出", brief: "实现乙的导出按钮",
                                 acceptance: "乙导出文件能打开"))
        store.addProject(name: "丙", directory: third.path)
        try check(store.allProjectsHandoffCount == 2)
        let markdown = try require(store.allProjectsHandoffMarkdown)
        try check(markdown.contains("甲 — 交接记录"))
        try check(markdown.contains("甲的登录"))
        try check(markdown.contains("乙 — 交接记录"))
        try check(markdown.contains("乙的导出"))
        try check(!markdown.contains("丙 — 交接记录"))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-handoff-records" && $0.keys == "⌃⌘H" })
        try check(KeyboardShortcuts.filter(query: "全部项目交接").contains { $0.id == "copy-all-handoff-records" })
    }

    func exportAllHandoffRecordsShortcut() throws {
        // ⌃⌘⇧H 导出全部项目交接记录为 Markdown 文
        // 件：一张卡都没有时没有可导的、菜单项禁用；
        // 两个项目各存一张、第三个没卡时，导出的就
        // 是复制全部项目交接记录同一份 Markdown，一
        // 个项目一段、没卡的项目不成段，默认文件名
        // 带日期。快捷键已登记，敲“导出全部项目交
        // 接”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        let third = directory.appending(path: "third")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: third, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allProjectsHandoffMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        try check(store.allProjectsHandoffMarkdown == nil)
        var project = try require(store.project)
        var business = try require(project.business)
        var developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "甲的登录", brief: "实现甲的登录表单"))
        store.addProject(name: "乙", directory: other.path)
        project = try require(store.project)
        business = try require(project.business)
        developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "乙的导出", brief: "实现乙的导出按钮"))
        store.addProject(name: "丙", directory: third.path)
        try check(store.allProjectsHandoffCount == 2)
        let markdown = try require(store.allProjectsHandoffMarkdown)
        try check(markdown.contains("甲 — 交接记录"))
        try check(markdown.contains("甲的登录"))
        try check(markdown.contains("乙 — 交接记录"))
        try check(markdown.contains("乙的导出"))
        try check(!markdown.contains("丙 — 交接记录"))
        try check(ConversationExport.filename(base: "交接记录", fileExtension: "md")
            .hasPrefix("交接记录-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-handoff-records" && $0.keys == "⌃⌘⇧H" })
        try check(KeyboardShortcuts.filter(query: "导出全部项目交接").contains { $0.id == "export-all-handoff-records" })
    }

    func copyDiagnosticsShortcut() throws {
        // ⌘⌥⇧\ 复制全部诊断日志：一条记录都没有时没
        // 有可复制的、菜单项禁用；记了两条后给出的就
        // 是日志页复制全部同一份文本，一行一条。快捷
        // 键已登记，敲“诊断日志”能查到。测完清掉日志，
        // 不影响后面的检查。
        AdapterDiagnostics.clear()
        defer { AdapterDiagnostics.clear() }
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.diagnosticCount == 0)
        try check(store.diagnosticsText == nil)
        AdapterDiagnostics.note("未知字段甲", source: "Codex")
        AdapterDiagnostics.note("未知事件乙", source: "Claude")
        try check(store.diagnosticCount == 2)
        let text = try require(store.diagnosticsText)
        try check(text.contains("未知字段甲"))
        try check(text.contains("未知事件乙"))
        try check(text == DiagnosticExport.text(entries: AdapterDiagnostics.entries()))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-diagnostics" && $0.keys == "⌘⌥⇧\\" })
        try check(KeyboardShortcuts.filter(query: "诊断日志").contains { $0.id == "copy-diagnostics" })
    }

    func exportDiagnosticsShortcut() throws {
        // ⌘⌥⇧1 导出全部诊断日志为 Markdown 文件：一
        // 条记录都没有时没有可导的、菜单项禁用；记了
        // 两条后导出的就是复制全部诊断日志同一份文
        // 本，默认文件名带日期。快捷键已登记，敲“导出
        // 全部诊断日志”能查到。测完清掉日志，不影响
        // 后面的检查。
        AdapterDiagnostics.clear()
        defer { AdapterDiagnostics.clear() }
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.diagnosticsText == nil)
        AdapterDiagnostics.note("未知字段甲", source: "Codex")
        AdapterDiagnostics.note("未知事件乙", source: "Claude")
        try check(store.diagnosticCount == 2)
        let text = try require(store.diagnosticsText)
        try check(text.contains("未知字段甲"))
        try check(text.contains("未知事件乙"))
        try check(ConversationExport.filename(base: "诊断日志", fileExtension: "md")
            .hasPrefix("诊断日志-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-diagnostics" && $0.keys == "⌘⌥⇧1" })
        try check(KeyboardShortcuts.filter(query: "导出全部诊断日志").contains { $0.id == "export-diagnostics" })
    }

    func copyRolePromptShortcut() throws {
        // ⌘⌥⇧` 复制当前分支角色提示词：没建项目时没
        // 有可复制的、菜单项禁用；建好后给出的就是存
        // 下来的提示词原文，改过提示词后跟着换。快捷
        // 键已登记，敲“角色提示词”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentRolePromptText == nil)
        store.addProject(name: "示例", directory: directory.path)
        var role = try require(store.role)
        try check(store.currentRolePromptText == role.instructions)
        try check(!(store.currentRolePromptText ?? "").isEmpty)
        role.instructions = "只维护 PRD，不写代码。"
        try check(store.saveRole(role))
        try check(store.currentRolePromptText == "只维护 PRD，不写代码。")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-role-prompt" && $0.keys == "⌘⌥⇧`" })
        try check(KeyboardShortcuts.filter(query: "角色提示词").contains { $0.id == "copy-role-prompt" })
    }

    func jumpPendingRoleShortcut() throws {
        // ⌘⌥⇧→ / ⌘⌥⇧← 上下跳有待确认卡的分支：没有
        // 卡时没有落点、菜单项禁用；两个项目各有一支有
        // 卡等着审时，下一个跨项目绕过去、上一个退回
        // 来，当前这支有卡也不原地打转。快捷键已登记，
        // 敲“有待确认卡”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextPendingRoleTarget == nil)
        try check(!store.jumpToNextPendingRole())
        try check(!store.jumpToPreviousPendingRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲的任务", brief: "做甲的事"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: businessB.id, target: testerB.id,
                                 title: "乙的任务", brief: "做乙的事"))
        // 当前在乙的主业务：下一个是乙的测试，再下一个
        // 绕回甲的开发，上一个退回乙的测试。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextPendingRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == testerB.id)
        try check(store.jumpToNextPendingRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == developerA.id)
        try check(store.jumpToPreviousPendingRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == testerB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-pending-role" && $0.keys == "⌘⌥⇧→" })
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-pending-role" && $0.keys == "⌘⌥⇧←" })
        try check(KeyboardShortcuts.filter(query: "有待确认卡").contains { $0.id == "next-pending-role" })
    }

    func jumpAwaitingRoleShortcut() async throws {
        // ⌘⇧→ / ⌘⇧← 上下跳等待回传的分支：没有已送
        // 达未回传的卡时没有落点、菜单项禁用；两个项
        // 目各有一支在等回传时，下一个跨项目绕过去、
        // 上一个退回来，当前这支在等也不原地打转。快
        // 捷键已登记，敲“等待回传”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.nextAwaitingRoleTarget == nil)
        try check(!store.jumpToNextAwaitingRole())
        try check(!store.jumpToPreviousAwaitingRole())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        // saveCard 新卡一律落成待确认，要确认跑完一轮
        // 才是已送达未回传，派单分支才算在等回传。
        let cardA = RelayCard(source: businessA.id, target: developerA.id,
                              title: "甲的任务", brief: "做甲的事")
        store.saveCard(cardA)
        store.confirmCard(cardA.id)
        try await waitForTurns(store)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        let cardB = RelayCard(source: businessB.id, target: testerB.id,
                              title: "乙的任务", brief: "做乙的事")
        store.saveCard(cardB)
        store.confirmCard(cardB.id)
        try await waitForTurns(store)
        // 当前在乙的主业务（自己也在等回传）：下一个
        // 绕回甲的主业务，再下一个回到乙的主业务，上
        // 一个退回甲的主业务。
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToNextAwaitingRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(store.jumpToNextAwaitingRole())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try check(store.jumpToPreviousAwaitingRole())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "next-awaiting-role" && $0.keys == "⌘⇧→" })
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-awaiting-role" && $0.keys == "⌘⇧←" })
        try check(KeyboardShortcuts.filter(query: "等待回传").contains { $0.id == "next-awaiting-role" })
    }

    func exportAllStarredShortcut() async throws {
        // ⌘⇧` 导出全部收藏为 Markdown 文件：没有收藏
        // 时没有可导的、菜单项禁用；收藏一条后导出的
        // 就是复制全部收藏清单同一份 Markdown，默认文
        // 件名和收藏一览导出同一口径。快捷键已登记，
        // 敲“导出全部收藏”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "结论在这里。")
        }
        try check(store.allStarredMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.allStarredMarkdown == nil)
        try check(store.send("甲的问题"))
        try await waitForTurns(store)
        let reply = try require(store.role?.messages.last)
        let role = try require(store.role)
        store.toggleStarred(messageID: reply.id, for: role.id)
        let markdown = try require(store.allStarredMarkdown)
        try check(markdown.contains("共 1 条收藏"))
        try check(markdown.contains("结论在这里。"))
        try check(ConversationExport.filename(base: "收藏一览", fileExtension: "md")
            .hasPrefix("收藏一览-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-starred" && $0.keys == "⌘⇧`" })
        try check(KeyboardShortcuts.filter(query: "导出全部收藏").contains { $0.id == "export-all-starred" })
    }

    func exportAllPendingShortcut() throws {
        // ⌘⌥⇧0 导出全部项目待确认清单为 Markdown 文
        // 件：没有待确认卡时没有可导的、菜单项禁用；
        // 两个项目各有一张时导出的就是复制全部清单同
        // 一份 Markdown，两张都在。快捷键已登记，敲
        // “导出全部项目待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.allPendingMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲的任务", brief: "做甲的事"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: businessB.id, target: testerB.id,
                                 title: "乙的任务", brief: "做乙的事"))
        try check(store.pendingCardTotal == 2)
        let markdown = try require(store.allPendingMarkdown)
        try check(markdown.contains("甲的任务"))
        try check(markdown.contains("乙的任务"))
        try check(ConversationExport.filename(base: "待确认清单", fileExtension: "md")
            .hasPrefix("待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-pending" && $0.keys == "⌘⌥⇧0" })
        try check(KeyboardShortcuts.filter(query: "导出全部项目待确认").contains { $0.id == "export-all-pending" })
    }

    func exportProjectPendingShortcut() throws {
        // ⌘⌥⇧2 导出本项目待确认清单为 Markdown 文
        // 件：本项目没有待确认卡时没有可导的、菜单项
        // 禁用；两个项目各有一张时导出的只含当前项目
        // 的一张，别项目的卡不混进来。快捷键已登记，
        // 敲“导出本项目待确认”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectPendingMarkdown == nil)
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessA.id, target: developerA.id,
                                 title: "甲的任务", brief: "做甲的事"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let testerB = try require(projectB.roles.first { $0.kind == .tester })
        store.saveCard(RelayCard(source: businessB.id, target: testerB.id,
                                 title: "乙的任务", brief: "做乙的事"))
        try check(store.currentProjectPendingCount == 1)
        let markdown = try require(store.currentProjectPendingMarkdown)
        try check(markdown.contains("乙的任务"))
        try check(!markdown.contains("甲的任务"))
        try check(ConversationExport.filename(base: "待确认清单", fileExtension: "md")
            .hasPrefix("待确认清单-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-project-pending" && $0.keys == "⌘⌥⇧2" })
        try check(KeyboardShortcuts.filter(query: "导出本项目待确认").contains { $0.id == "export-project-pending" })
    }

    func copyAllTemplatesShortcut() throws {
        // ⌘⌥⇧. 复制全部口令模板清单：一条模板都没有
        // 时没有可复制的、菜单项禁用；存了两条后给出
        // 的清单标题正文都在、顺序和存的一致，空白模
        // 板不混进来。快捷键已登记，敲“口令模板清单”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.templateCount == 0)
        try check(store.allTemplatesMarkdown == nil)
        try check(PromptTemplates.markdown([]).isEmpty)
        store.replaceTemplates([
            PromptTemplate(title: " 查日志 ", body: " 看一下最近的错误日志 "),
            PromptTemplate(title: "发版检查", body: "跑一遍发版前检查"),
            PromptTemplate(title: "  ", body: "只有空白标题不算"),
        ])
        try check(store.templateCount == 2)
        let markdown = try require(store.allTemplatesMarkdown)
        try check(markdown.contains("# 常用口令模板"))
        try check(markdown.contains("共 2 条"))
        try check(markdown.contains("## 查日志"))
        try check(markdown.contains("看一下最近的错误日志"))
        try check(markdown.contains("## 发版检查"))
        try check(!markdown.contains("只有空白标题不算"))
        try check(markdown == PromptTemplates.markdown(store.data.promptTemplates))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-templates" && $0.keys == "⌘⌥⇧." })
        try check(KeyboardShortcuts.filter(query: "口令模板清单").contains { $0.id == "copy-all-templates" })
    }

    func copyShortcutsShortcut() throws {
        // ⌘⌥⇧/ 复制快捷键一览：给出的就是一览复制全
        // 部同一份文本，标题行在、条数和一览一致，刚
        // 登记的这条自己也在里面。快捷键已登记，敲
        // “复制快捷键一览”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.shortcutCount == KeyboardShortcuts.all.count)
        try check(store.shortcutCount > 100)
        let text = store.shortcutsText
        try check(text.hasPrefix("DevRelay 快捷键一览"))
        try check(text == KeyboardShortcuts.text(items: KeyboardShortcuts.all))
        try check(text.contains("⌘⌥⇧/ — 复制快捷键一览"))
        try check(text.components(separatedBy: "\n").count == store.shortcutCount + 1)
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-shortcuts" && $0.keys == "⌘⌥⇧/" })
        try check(KeyboardShortcuts.filter(query: "复制快捷键一览").contains { $0.id == "copy-shortcuts" })
    }

    func copyProjectOverviewShortcut() async throws {
        // ⌘⇧Z 复制当前项目概览：没建项目时没有可复制
        // 的、菜单项禁用；建好后给出的就是项目设置里
        // 同一份概览文案，发过一轮消息数跟着涨。快捷
        // 键已登记，敲“项目概览”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectOverviewText == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectOverviewText == "3 个分支 · 0 条消息 · 0 张交接卡")
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.currentProjectOverviewText == "3 个分支 · 2 条消息 · 0 张交接卡")
        let project = try require(store.project)
        try check(store.currentProjectOverviewText == ProjectOverview.summary(for: project))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-overview" && $0.keys == "⌘⇧Z" })
        try check(KeyboardShortcuts.filter(query: "项目概览").contains { $0.id == "copy-project-overview" })
    }

    func copyAllProjectsOverviewShortcut() throws {
        // ⌘⌥⇧3 复制全部项目概览：一个项目都没有时没
        // 有可复制的、菜单项禁用；建了两个项目后给出
        // 的文本一行一个项目、顺序和项目顺序一致，每
        // 行带项目名和项目设置同一份概览文案。快捷键
        // 已登记，敲“全部项目概览”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.projectTotalCount == 0)
        try check(store.allProjectsOverviewText == nil)
        store.addProject(name: "甲", directory: directory.path)
        store.addProject(name: "乙", directory: other.path)
        try check(store.projectTotalCount == 2)
        let text = try require(store.allProjectsOverviewText)
        let lines = text.components(separatedBy: "\n")
        try check(lines.count == 2)
        try check(lines[0] == "甲：3 个分支 · 0 条消息 · 0 张交接卡")
        try check(lines[1] == "乙：3 个分支 · 0 条消息 · 0 张交接卡")
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-all-projects-overview" && $0.keys == "⌘⌥⇧3" })
        try check(KeyboardShortcuts.filter(query: "全部项目概览").contains { $0.id == "copy-all-projects-overview" })
    }

    func exportAllProjectsOverviewShortcut() throws {
        // ⌃⌘O 导出全部项目概览为 Markdown 文件：一个
        // 项目都没有时没有可导的、菜单项禁用；建了两
        // 个项目后导出的就是复制全部项目概览同一份文
        // 本，一行一个项目，默认文件名带日期。快捷键
        // 已登记，敲“导出全部项目概览”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.projectTotalCount == 0)
        try check(store.allProjectsOverviewText == nil)
        store.addProject(name: "甲", directory: directory.path)
        store.addProject(name: "乙", directory: other.path)
        try check(store.projectTotalCount == 2)
        let text = try require(store.allProjectsOverviewText)
        let lines = text.components(separatedBy: "\n")
        try check(lines.count == 2)
        try check(lines[0] == "甲：3 个分支 · 0 条消息 · 0 张交接卡")
        try check(lines[1] == "乙：3 个分支 · 0 条消息 · 0 张交接卡")
        try check(ConversationExport.filename(base: "项目概览", fileExtension: "md")
            .hasPrefix("项目概览-"))
        try check(KeyboardShortcuts.all.contains { $0.id == "export-all-projects-overview" && $0.keys == "⌃⌘O" })
        try check(KeyboardShortcuts.filter(query: "导出全部项目概览").contains { $0.id == "export-all-projects-overview" })
    }

    func jumpRunningShortcut() async throws {
        // ⌘⌥] / ⌘⌥[ 上下跳正在执行的分支：没在跑时没
        // 有落点、菜单项禁用；两个项目各有一支在跑时，
        // 下一个跨项目绕过去、上一个退回来，当前这支在
        // 跑也不原地打转。快捷键已登记，敲“正在执行”
        // 能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            try await Task.sleep(for: .milliseconds(800))
            return AgentReply(text: "好的。")
        }
        try check(store.nextRunningTarget == nil)
        try check(!store.jumpToNextRunning())
        try check(!store.jumpToPreviousRunning())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        try check(store.send("甲的第一句"))
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        try check(store.send("乙的第一句"))
        for _ in 0..<200 {
            if store.isRunning(businessA.id), store.isRunning(businessB.id) { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.isRunning(businessA.id))
        try check(store.isRunning(businessB.id))
        // 当前在乙的主业务，下一个绕回甲的主业务。
        try check(store.jumpToNextRunning())
        try check(store.selectedProjectID == projectA.id)
        try check(store.selectedRoleID == businessA.id)
        // 上一个退回乙的主业务。
        try check(store.jumpToPreviousRunning())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == businessB.id)
        try await waitForTurns(store)
        try check(store.nextRunningTarget == nil)
        try check(!store.jumpToNextRunning())
        try check(KeyboardShortcuts.all.contains { $0.id == "next-running" && $0.keys == "⌘⌥]" })
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-running" && $0.keys == "⌘⌥[" })
        try check(KeyboardShortcuts.filter(query: "正在执行").contains { $0.id == "next-running" })
        try check(KeyboardShortcuts.filter(query: "正在执行").contains { $0.id == "prev-running" })
    }

    func clearCurrentDraftShortcut() throws {
        // ⌘⌥⇧; 清空当前草稿：没建项目、没草稿或只有
        // 空白时请求不发、菜单项禁用；存了草稿后能请
        // 求，请求走输入框共用通道。快捷键已登记，敲
        // “清空当前草稿”能查到。测完恢复原草稿。
        let original = UserDefaults.standard.dictionary(forKey: ComposerDrafts.defaultsKey)
        defer {
            if let original {
                UserDefaults.standard.set(original, forKey: ComposerDrafts.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: ComposerDrafts.defaultsKey)
            }
        }
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(!store.canClearCurrentDraft)
        try check(!store.requestClearCurrentDraft())
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.role)
        ComposerDrafts.save([:])
        try check(!store.canClearCurrentDraft)
        try check(!store.requestClearCurrentDraft())
        ComposerDrafts.save([business.id: "   "])
        try check(!store.canClearCurrentDraft)
        ComposerDrafts.save([business.id: "先看第一阶段的 PRD"])
        try check(store.canClearCurrentDraft)
        let before = store.composerRequest.counter
        try check(store.requestClearCurrentDraft())
        try check(store.composerRequest.counter == before + 1)
        try check(store.composerRequest.action == .clearDraft)
        try check(KeyboardShortcuts.all.contains { $0.id == "clear-current-draft" && $0.keys == "⌘⌥⇧;" })
        try check(KeyboardShortcuts.filter(query: "清空当前草稿").contains { $0.id == "clear-current-draft" })
    }

    func copyProjectPendingShortcut() throws {
        // ⌘⇧' 复制本项目待确认清单：没建项目、或没有
        // 待确认卡时没有可复制的、菜单项禁用；存了待
        // 确认卡后给出的就是总览复制同一份 Markdown，
        // 只含当前项目一段。快捷键已登记，敲“待确认
        // 清单”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectPendingCount == 0)
        try check(store.currentProjectPendingMarkdown == nil)
        store.addProject(name: "示例", directory: directory.path)
        try check(store.currentProjectPendingMarkdown == nil)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "落地登录", brief: "实现登录表单"))
        try check(store.currentProjectPendingCount == 1)
        let markdown = try require(store.currentProjectPendingMarkdown)
        try check(markdown.contains("落地登录"))
        try check(markdown.contains("实现登录表单"))
        let current = try require(store.project)
        try check(markdown == PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [current])))
        try check(KeyboardShortcuts.all.contains { $0.id == "copy-project-pending" && $0.keys == "⌘⇧'" })
        try check(KeyboardShortcuts.filter(query: "待确认清单").contains { $0.id == "copy-project-pending" })
    }

    func reviewProjectPendingShortcut() throws {
        // ⌘⌥⇧] 审本项目下一张待确认卡：没建项目、或本
        // 项目没有待确认卡时没有落点、菜单项禁用；别
        // 项目有更老的卡也不混进来，取的是本项目最老
        // 的一张，选中切到它的接收分支。快捷键已登记，
        // 敲“审本项目”能查到。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let other = directory.appending(path: "other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "好的。")
        }
        try check(store.currentProjectNextPendingCardTarget == nil)
        try check(!store.reviewNextPendingCardInCurrentProject())
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        try check(!store.reviewNextPendingCardInCurrentProject())
        // 甲先存一张更老的卡，再切到乙存两张。
        let older = RelayCard(source: businessA.id, target: developerA.id,
                              title: "甲的老卡", brief: "先派的")
        store.saveCard(older)
        store.addProject(name: "乙", directory: other.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        let firstB = RelayCard(source: businessB.id, target: developerB.id,
                               title: "乙的第一张", brief: "乙先派的")
        store.saveCard(firstB)
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙的第二张", brief: "乙后派的"))
        try check(store.currentProjectNextPendingCardTarget?.cardID == firstB.id)
        try check(store.reviewNextPendingCardInCurrentProject())
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.pendingCardJump == firstB.id)
        try check(KeyboardShortcuts.all.contains { $0.id == "review-project-pending" && $0.keys == "⌘⌥⇧]" })
        try check(KeyboardShortcuts.filter(query: "审本项目").contains { $0.id == "review-project-pending" })
    }

    func messageDaysJumpTargetsListDays() throws {
        // 按日期跳转：每天一个入口，文案和分隔线一致，跳到那天第一条消息；
        // 空对话没有入口。
        let calendar = Calendar.current
        let now = try require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        let yesterday = try require(calendar.date(byAdding: .day, value: -1, to: now))
        let first = RelayMessage(isUser: true, text: "昨天一", created: yesterday)
        let second = RelayMessage(isUser: false, text: "昨天二", created: yesterday.addingTimeInterval(60))
        let third = RelayMessage(isUser: true, text: "今天", created: now)
        let targets = MessageDays.jumpTargets(for: [first, second, third], now: now)
        try check(targets.count == 2)
        try check(targets.map(\.label) == ["昨天", "今天"])
        try check(targets.map(\.messageID) == [first.id, third.id])
        // 每天几条消息跟着入口走，菜单里写清“昨天 · 2 条”。
        try check(targets.map(\.count) == [2, 1])
        try check(MessageDays.jumpTargets(for: []).isEmpty)
    }

    func messageClockStringShowsTime() throws {
        // 消息时刻只显示时和分：14:32、09:05，不带日期，日期由分隔线承担。
        let afternoon = try require(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        try check(RelayTime.clockString(from: afternoon) == "14:32")
        let morning = try require(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 9, minute: 5)))
        try check(RelayTime.clockString(from: morning) == "09:05")
    }

    func messageFullTimeStringShowsDateAndTime() throws {
        // 时刻悬停显示完整日期时间：只看“14:32”不知道是哪一天，往前翻几天前
        // 的消息时鼠标停在时刻上看一眼就知道，不用再去找日期分隔线。
        let afternoon = try require(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 14, minute: 32)))
        try check(RelayTime.fullString(from: afternoon) == "2026年12月11日 14:32")
        let morning = try require(Calendar.current.date(from: DateComponents(year: 2026, month: 1, day: 5, hour: 9, minute: 5)))
        try check(RelayTime.fullString(from: morning) == "2026年1月5日 09:05")
    }

    func roleStatusRunningAwaitingIdle() throws {
        // 分支状态：正在跑一轮优先显示执行中；没在跑、派出去的卡已送达未回传时
        // 显示等待回传；其余空闲；发给别人的卡不算。
        let role = RelayRole(kind: .developer)
        let now = Date()
        let started = now.addingTimeInterval(-42)
        try check(RoleStatus.status(for: role, running: true, startedAt: started, cards: [], now: now)
            == .running(startedAt: started))
        try check(RoleStatus.status(for: role, running: false, startedAt: nil, cards: [], now: now) == .idle)
        let sent = RelayCard(source: role.id, target: UUID(), title: "做", brief: "做", status: .sent)
        try check(RoleStatus.status(for: role, running: false, startedAt: nil, cards: [sent], now: now)
            == .awaitingReturn)
        let returned = RelayCard(source: role.id, target: UUID(), title: "做", brief: "做", status: .returned)
        try check(RoleStatus.status(for: role, running: false, startedAt: nil, cards: [returned], now: now) == .idle)
        let other = RelayCard(source: UUID(), target: role.id, title: "做", brief: "做", status: .sent)
        try check(RoleStatus.status(for: role, running: false, startedAt: nil, cards: [other], now: now) == .idle)
    }

    func roleStatusAwaitingReturnSince() throws {
        // 等回传等了多久：取最早一张已送达未回传卡的送达时间；没有 updated 的
        // 旧数据用创建时间兜底；已回传、发给别人的卡不算；一张都没有时返回 nil。
        let role = RelayRole(kind: .developer)
        let base = Date(timeIntervalSince1970: 1_767_000_000)
        let older = RelayCard(source: role.id, target: UUID(), title: "一", brief: "一",
                              status: .sent, created: base, updated: base.addingTimeInterval(60))
        let newer = RelayCard(source: role.id, target: UUID(), title: "二", brief: "二",
                              status: .sent, created: base.addingTimeInterval(3600),
                              updated: base.addingTimeInterval(3660))
        let returned = RelayCard(source: role.id, target: UUID(), title: "三", brief: "三", status: .returned,
                                 created: base, updated: base.addingTimeInterval(30))
        let other = RelayCard(source: UUID(), target: role.id, title: "四", brief: "四", status: .sent,
                              created: base, updated: base.addingTimeInterval(10))
        try check(RoleStatus.awaitingReturnSince(cards: [newer, older, returned, other], for: role.id)
            == base.addingTimeInterval(60))
        let legacy = RelayCard(source: role.id, target: UUID(), title: "五", brief: "五",
                               status: .sent, created: base.addingTimeInterval(120))
        try check(RoleStatus.awaitingReturnSince(cards: [legacy], for: role.id) == base.addingTimeInterval(120))
        try check(RoleStatus.awaitingReturnSince(cards: [returned, other], for: role.id) == nil)
        try check(RoleStatus.awaitingReturnSince(cards: [], for: role.id) == nil)
    }

    func cardFilterCountsPerStatus() throws {
        // 筛选药丸上的计数：每个状态有几张一眼看到，全部就是总数；空列表全是 0。
        let source = UUID()
        let target = UUID()
        let cards = [
            RelayCard(source: source, target: target, title: "一", brief: "一", status: .pending),
            RelayCard(source: source, target: target, title: "二", brief: "二", status: .pending),
            RelayCard(source: source, target: target, title: "三", brief: "三", status: .sending),
            RelayCard(source: source, target: target, title: "四", brief: "四", status: .failed),
        ]
        let counts = CardFilter.counts(cards: cards)
        try check(counts[.all] == 4)
        try check(counts[.pending] == 2)
        try check(counts[.active] == 1)
        try check(counts[.failed] == 1)
        try check(CardFilter.counts(cards: []).values.allSatisfy { $0 == 0 })
    }

    func cardFilterAppliesOverdue() throws {
        // 交接卡只看超期：只留待确认里放超过一天的卡；待确认的新卡和
        // 已送达的旧卡都不命中；计数里的超期数也要对得上。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let old = now.addingTimeInterval(-2 * 24 * 60 * 60)
        let recent = now.addingTimeInterval(-60 * 60)
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "超期的卡", brief: "放了两天", created: old),
            RelayCard(source: business.id, target: developer.id, title: "刚发的卡", brief: "一小时前", created: recent),
            RelayCard(source: business.id, target: developer.id, title: "已送达的旧卡", brief: "放了两天", status: .sent, created: old),
        ]
        let name = { (id: UUID) in project.role(id)?.name }
        let overdue = CardFilter.apply(cards: project.cards, status: .overdue, target: nil, query: "", roleName: name, now: now)
        try check(overdue.map(\.title) == ["超期的卡"])
        try check(CardFilter.counts(cards: project.cards, now: now)[.overdue] == 1)
    }

    func messageSpeakerFilterApplies() throws {
        // 按发言人筛选：我的消息、AI 回复、交接消息各一类；交接消息以卡片为准，
        // 不混进 AI 回复里。
        let cardID = UUID()
        let messages = [
            RelayMessage(isUser: true, text: "我"),
            RelayMessage(isUser: false, text: "AI"),
            RelayMessage(isUser: false, text: "交接", handoffCardIDs: [cardID]),
            RelayMessage(isUser: true, text: "我又"),
        ]
        try check(MessageSpeakerFilter.apply(messages: messages, speaker: .all).count == 4)
        try check(MessageSpeakerFilter.apply(messages: messages, speaker: .user).map(\.text) == ["我", "我又"])
        try check(MessageSpeakerFilter.apply(messages: messages, speaker: .assistant).map(\.text) == ["AI"])
        try check(MessageSpeakerFilter.apply(messages: messages, speaker: .handoff).map(\.text) == ["交接"])
    }

    func projectNoteIsSavedWithProject() throws {
        // 项目备注：项目设置里写一句话，保存后重启应用还在；旧数据没有备注字段时为空。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "示例", directory: directory.path, note: " 大众三期 ")
        try check(store.project?.note == "大众三期")
        let project = try require(store.project)
        try check(store.saveProject(project.id, name: project.name, directory: project.directory, note: "改后备注"))
        let reopened = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        try check(reopened.project?.note == "改后备注")
        let legacy = #"{"id":"6F2B1C3A-0000-4000-8000-000000000001","name":"旧项目","directory":"/tmp"}"#.data(using: .utf8)!
        let restored = try JSONDecoder().decode(RelayProject.self, from: legacy)
        try check(restored.note.isEmpty)
    }

    func messageFoldNeedsFoldAndPreview() throws {
        // 长消息折叠：1200 字以内不折；超了先看开头，预览优先在段落边界断开。
        let short = String(repeating: "字", count: 800)
        try check(!MessageFold.needsFold(short))
        try check(MessageFold.preview(short) == short)
        let first = String(repeating: "甲", count: 500)
        let second = String(repeating: "乙", count: 1500)
        let long = first + "\n\n" + second
        try check(MessageFold.needsFold(long))
        try check(MessageFold.preview(long) == first)
        try check(MessageFold.preview(long).count < long.count)
    }

    func messageFoldPreviewHardCutsLongParagraph() throws {
        // 没有段落边界的长段落：预览硬切到 1200 字，不多不少。
        let long = String(repeating: "字", count: 2000)
        try check(MessageFold.preview(long).count == MessageFold.threshold)
    }

    func messageFoldPreviewClosesCodeFence() throws {
        // 预览里被截断的代码块要补结束标记，否则渲染会把后面的内容吞进代码块。
        let head = "```swift\n" + String(repeating: "x", count: 1300)
        try check(MessageFold.needsFold(head))
        try check(MessageFold.preview(head).hasSuffix("\n```"))
        // 围栏本来就成对时不补。
        let closed = "```\ncode\n```\n" + String(repeating: "y", count: 1300)
        try check(!MessageFold.preview(closed).hasSuffix("\n```"))
    }

    func messageFoldAnyNeedsFold() throws {
        // 展开全部长消息的入口：对话里只要有一条超 1200 字就给入口，全是短消息不给。
        let short = String(repeating: "字", count: 800)
        let long = String(repeating: "字", count: 2000)
        try check(!MessageFold.anyNeedsFold([]))
        try check(!MessageFold.anyNeedsFold([short, short]))
        try check(MessageFold.anyNeedsFold([short, long]))
        try check(MessageFold.anyNeedsFold([long]))
    }

    func cardOverdueCountsPendingOlderThanADay() throws {
        // 超期提醒：只有待确认且放超过一天的卡才算；已发送的不算，刚放的不算。
        let now = Date()
        let source = UUID()
        let target = UUID()
        let old = RelayCard(source: source, target: target, title: "老", brief: "老",
                            status: .pending, created: now.addingTimeInterval(-90000))
        let fresh = RelayCard(source: source, target: target, title: "新", brief: "新",
                              status: .pending, created: now.addingTimeInterval(-3600))
        let sent = RelayCard(source: source, target: target, title: "已发", brief: "已发",
                             status: .sent, created: now.addingTimeInterval(-200000))
        try check(CardOverdue.overdue(cards: [old, fresh, sent], now: now).map(\.title) == ["老"])
        try check(CardOverdue.summary(for: [fresh, sent], now: now) == nil)
        let summary = try require(CardOverdue.summary(for: [old, fresh], now: now))
        try check(summary.contains("1 张待确认卡已放超过 1 天"))
        try check(summary.contains("已等 1 天"))
    }

    func cardOverdueFlagsSingleCard() throws {
        // 单张卡是否超期：待处理总览的行和交接面板的卡片行共用这一条线；
        // 刚放的待确认不算，已发送的放再久也不算。
        let now = Date()
        let source = UUID()
        let target = UUID()
        let old = RelayCard(source: source, target: target, title: "老", brief: "老",
                            status: .pending, created: now.addingTimeInterval(-90000))
        let fresh = RelayCard(source: source, target: target, title: "新", brief: "新",
                              status: .pending, created: now.addingTimeInterval(-3600))
        let sent = RelayCard(source: source, target: target, title: "已发", brief: "已发",
                             status: .sent, created: now.addingTimeInterval(-200000))
        try check(CardOverdue.isOverdue(old, now: now) == true)
        try check(CardOverdue.isOverdue(fresh, now: now) == false)
        try check(CardOverdue.isOverdue(sent, now: now) == false)
    }

    func cardGroupingGroupsByTargetInOrder() throws {
        // 按接收分支分组：分组顺序按卡片首次出现的接收分支排，组内保持原有顺序。
        let source = UUID()
        let dev = UUID()
        let tester = UUID()
        let cards = [
            RelayCard(source: source, target: dev, title: "一", brief: "一"),
            RelayCard(source: source, target: tester, title: "二", brief: "二"),
            RelayCard(source: source, target: dev, title: "三", brief: "三"),
        ]
        let groups = CardGrouping.groups(cards: cards)
        try check(groups.map(\.target) == [dev, tester])
        try check(groups[0].cards.map(\.title) == ["一", "三"])
        try check(groups[1].cards.map(\.title) == ["二"])
        try check(CardGrouping.groups(cards: []).isEmpty)
    }

    func cardGroupingGroupsByStatusInOrder() throws {
        // 按状态分组：组按固定状态顺序排（待确认、执行中、失败……），待确认永远
        // 在最上面；只有出现过的状态才成组，组内保持原有顺序。
        let source = UUID()
        let target = UUID()
        func card(_ title: String, _ status: CardStatus) -> RelayCard {
            RelayCard(source: source, target: target, title: title, brief: title, status: status)
        }
        let cards = [
            card("失败一", .failed),
            card("待确认一", .pending),
            card("执行中一", .sending),
            card("待确认二", .pending),
            card("已送达一", .sent),
        ]
        let groups = CardGrouping.groupsByStatus(cards: cards)
        try check(groups.map(\.status) == [.pending, .sending, .failed, .sent])
        try check(groups[0].cards.map(\.title) == ["待确认一", "待确认二"])
        try check(groups[2].cards.map(\.title) == ["失败一"])
        try check(CardGrouping.groupsByStatus(cards: []).isEmpty)
    }

    func adapterDiagnosticsKeepsRecentEntries() throws {
        // 诊断日志：同一标签只记一次；超过 100 条只留最近 100 条；清空后重记。
        AdapterDiagnostics.clear()
        defer { AdapterDiagnostics.clear() }
        AdapterDiagnostics.note("未知 A", source: "Codex")
        AdapterDiagnostics.note("未知 A", source: "Codex")
        AdapterDiagnostics.note("未知 B", source: "Claude")
        try check(AdapterDiagnostics.entries().map(\.label) == ["未知 A", "未知 B"])
        for index in 0..<150 { AdapterDiagnostics.note("第 \(index) 条", source: "自配模型") }
        let entries = AdapterDiagnostics.entries()
        try check(entries.count == AdapterDiagnostics.maximumEntries)
        try check(entries.first?.label == "第 50 条")
        try check(entries.last?.label == "第 149 条")
        AdapterDiagnostics.clear()
        try check(AdapterDiagnostics.entries().isEmpty)
        AdapterDiagnostics.note("未知 A", source: "Codex")
        try check(AdapterDiagnostics.entries().map(\.label) == ["未知 A"])
    }

    func adapterDiagnosticsFiltersBySource() throws {
        // 诊断日志按来源筛选：记的时候带上来源，筛 Codex 只剩 Codex 的，
        // 不筛全留着，不存在的来源一条没有；来源也跟着记录一起存。
        AdapterDiagnostics.clear()
        defer { AdapterDiagnostics.clear() }
        AdapterDiagnostics.note("Codex 未知 A", source: "Codex")
        AdapterDiagnostics.note("Claude 未知 B", source: "Claude")
        AdapterDiagnostics.note("SSE 未知 C", source: "自配模型")
        let entries = AdapterDiagnostics.entries()
        try check(entries.map(\.source) == ["Codex", "Claude", "自配模型"])
        try check(AdapterDiagnostics.filtered(entries, source: "Codex").map(\.label) == ["Codex 未知 A"])
        try check(AdapterDiagnostics.filtered(entries, source: "Claude").map(\.label) == ["Claude 未知 B"])
        try check(AdapterDiagnostics.filtered(entries, source: nil).count == 3)
        try check(AdapterDiagnostics.filtered(entries, source: "没有这个来源").isEmpty)
    }

    func adapterDiagnosticsFiltersByKeyword() throws {
        // 诊断日志关键字搜索：搜未知字段名直接定位，不区分大小写，来源名
        // 也能搜；和来源筛选叠加；空关键字或纯空白等于不筛。
        AdapterDiagnostics.clear()
        defer { AdapterDiagnostics.clear() }
        AdapterDiagnostics.note("Codex 未知字段 threadGoal", source: "Codex")
        AdapterDiagnostics.note("Claude 未知事件 GoalUpdated", source: "Claude")
        AdapterDiagnostics.note("SSE 未知字段 usage", source: "自配模型")
        let entries = AdapterDiagnostics.entries()
        try check(AdapterDiagnostics.filtered(entries, source: nil, query: "goal").count == 2)
        try check(AdapterDiagnostics.filtered(entries, source: nil, query: " usage ").map(\.source) == ["自配模型"])
        try check(AdapterDiagnostics.filtered(entries, source: nil, query: "claude").map(\.label) == ["Claude 未知事件 GoalUpdated"])
        try check(AdapterDiagnostics.filtered(entries, source: "Codex", query: "goal").map(\.source) == ["Codex"])
        try check(AdapterDiagnostics.filtered(entries, source: "Codex", query: "usage").isEmpty)
        try check(AdapterDiagnostics.filtered(entries, source: nil, query: "  ").count == 3)
        try check(AdapterDiagnostics.filtered(entries, source: nil, query: "没有这个词").isEmpty)
    }

    func adapterDiagnosticsHasActiveFilterDetectsSource() throws {
        // 诊断日志一键清除筛选：来源是全部时不给入口，选了某家
        // 才算有筛选，和待处理总览、全局搜索同一口径。
        try check(!AdapterDiagnostics.hasActiveFilter())
        try check(!AdapterDiagnostics.hasActiveFilter(source: nil))
        try check(AdapterDiagnostics.hasActiveFilter(source: "Codex"))
        try check(AdapterDiagnostics.hasActiveFilter(source: "自配模型"))
    }

    func diagnosticExportTextAndFilename() throws {
        // 诊断日志导出到文件：正文和“复制全部”是同一份文本，一行一条、前面带时刻；
        // 文件名带导出日期；空日志导出来是空文本。基准时间取当天中午 12 点（UTC），
        // 避开午夜边界，文件名里的年月日不受时区影响。
        let first = Date(timeIntervalSince1970: 1_767_268_800)
        let second = first.addingTimeInterval(60)
        let entries = [
            DiagnosticEntry(date: first, label: "未知 A", source: "Codex"),
            DiagnosticEntry(date: second, label: "未知 B", source: "Claude"),
        ]
        try check(DiagnosticExport.text(entries: entries)
            == "\(RelayTime.clockString(from: first)) 未知 A\n\(RelayTime.clockString(from: second)) 未知 B")
        try check(DiagnosticExport.text(entries: []).isEmpty)
        // 单行复制和整份文本同一口径：时刻加标签，第一行就是 line 的结果。
        try check(DiagnosticExport.line(entry: entries[0])
            == "\(RelayTime.clockString(from: first)) 未知 A")
        try check(DiagnosticExport.text(entries: entries)
            .hasPrefix(DiagnosticExport.line(entry: entries[0]) + "\n"))
        try check(DiagnosticExport.filename(date: first) == "DevRelay-诊断日志-20260101.txt")
    }

    func conversationStartersForEachRole() throws {
        // 快捷开场：每个角色都有建议，主业务的第一条就是派单；没有空建议。
        for kind in RoleKind.allCases {
            let suggestions = ConversationStarters.suggestions(for: kind)
            try check(!suggestions.isEmpty)
            try check(suggestions.allSatisfy { !$0.trimmed.isEmpty })
        }
        try check(ConversationStarters.suggestions(for: .business).first?.contains("任务卡") == true)
        try check(ConversationStarters.suggestions(for: .requirement).first?.contains("合并") == true)
    }

    func branchAttachmentsCollectInOrder() throws {
        // 附件一览：按消息顺序收集，摘要取消息首行、超长截断，没正文时用“用户消息”。
        let messages = [
            RelayMessage(isUser: true, text: "先看这张图", attachments: [RelayAttachment(name: "a.png", isImage: true)]),
            RelayMessage(isUser: false, text: "好的", attachments: []),
            RelayMessage(isUser: false, text: "这是报告\n第二行",
                         attachments: [RelayAttachment(name: "b.pdf", isImage: false),
                                       RelayAttachment(name: "c.png", isImage: true)]),
            RelayMessage(isUser: true, text: "", attachments: [RelayAttachment(name: "d.txt", isImage: false)]),
            RelayMessage(isUser: false, text: String(repeating: "字", count: 50),
                         attachments: [RelayAttachment(name: "e.png", isImage: true)]),
        ]
        let entries = BranchAttachments.collect(from: messages)
        try check(entries.map(\.attachment.name) == ["a.png", "b.pdf", "c.png", "d.txt", "e.png"])
        try check(entries.map(\.messageIndex) == [0, 2, 2, 3, 4])
        try check(entries[1].snippet == "这是报告")
        try check(entries[3].snippet == "用户消息")
        try check(entries[0].isUserMessage)
        try check(!entries[1].isUserMessage)
        try check(entries[4].snippet.count == 41)
        try check(entries[4].snippet.hasSuffix("…"))
    }

    func conversationExportPlainTextAndJSON() throws {
        // 导出纯文本与 JSON：纯文本不带 Markdown 标记；JSON 能解回来，字段齐全。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        let messages = [
            RelayMessage(isUser: true, text: "核对退款规则"),
            RelayMessage(isUser: false, text: "已核对。", attachments: [RelayAttachment(name: "截图.png", isImage: true)],
                         activity: ["思路：读了退款代码"]),
        ]
        let text = ConversationExport.plainText(projectName: project.name, role: role,
                                                messages: messages, displayText: \.text)
        try check(text.hasPrefix("示例 — 主业务\n\n模型：Codex\n"))
        try check(text.contains("用户 · "))
        try check(text.contains("\n核对退款规则"))
        try check(!text.contains("#"))
        try check(text.contains("附件：截图.png"))

        let json = ConversationExport.json(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        struct Decoded: Decodable {
            struct Message: Decodable {
                var speaker: String
                var text: String
                var created: String
                var starred: Bool
                var attachments: [String]
                var activity: [String]
            }
            var project: String
            var role: String
            var model: String
            var messages: [Message]
        }
        let decoded = try JSONDecoder().decode(Decoded.self, from: json.data(using: .utf8)!)
        try check(decoded.project == "示例")
        try check(decoded.messages.count == 2)
        try check(!decoded.messages[0].created.isEmpty)
        try check(decoded.messages[1].attachments == ["截图.png"])
        try check(decoded.messages[1].activity == ["思路：读了退款代码"])
    }

    func conversationExportMarksStarred() throws {
        // 导出 Markdown 时收藏的消息带“已收藏”标记，没收藏的不带。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        var starred = RelayMessage(isUser: false, text: "关键结论")
        starred.starred = true
        let messages = [starred, RelayMessage(isUser: false, text: "普通回复")]
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: \.text)
        try check(markdown.contains("关键结论\n- 已收藏"))
        try check(!markdown.contains("普通回复\n- 已收藏"))
    }

    func conversationExportIncludesTimestamps() throws {
        // 导出带时间：第一条和换了天的消息写完整日期加时分，同一天只写时分；
        // JSON 里的 created 是 ISO 8601，能解回时间。
        let calendar = Calendar.current
        func date(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
        }
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        let messages = [
            RelayMessage(isUser: true, text: "第一天的问题", created: date(10, 9, 30)),
            RelayMessage(isUser: false, text: "第二天的回复", created: date(11, 9, 30)),
            RelayMessage(isUser: true, text: "同一天的追问", created: date(11, 10, 0)),
        ]
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: \.text)
        try check(markdown.contains("## 用户 · 2026年12月10日 09:30"))
        try check(markdown.contains("## 主业务 · 2026年12月11日 09:30"))
        try check(markdown.contains("## 用户 · 10:00"))
        try check(!markdown.contains("2026年12月11日 10:00"))
        let text = ConversationExport.plainText(projectName: project.name, role: role,
                                                messages: messages, displayText: \.text)
        try check(text.contains("用户 · 2026年12月10日 09:30："))
        try check(text.contains("用户 · 10:00："))
        let json = ConversationExport.json(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        struct Decoded: Decodable {
            struct Message: Decodable { var created: String }
            var messages: [Message]
        }
        let decoded = try JSONDecoder().decode(Decoded.self, from: json.data(using: .utf8)!)
        // ISO 8601 自带时区，不能按字符串前缀比（跑测试的机器时区不定）：解回时间再比。
        let iso = ISO8601DateFormatter()
        try check(iso.date(from: decoded.messages[0].created) == date(10, 9, 30))
        try check(iso.date(from: decoded.messages[2].created) == date(11, 10, 0))
    }

    func conversationExportFilenameHasDate() throws {
        // 导出文件名带日期：同一天导两次不撞名字；/ \\ : 换成 -；
        // 空名字给个“导出”；后缀跟着导出格式走。
        let day = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 12))!
        try check(ConversationExport.filename(base: "示例-开发", fileExtension: "md", date: day)
                  == "示例-开发-20261212.md")
        try check(ConversationExport.filename(base: "开发/登录:测试", fileExtension: "json", date: day)
                  == "开发-登录-测试-20261212.json")
        try check(ConversationExport.filename(base: "  ", fileExtension: "md", date: day)
                  == "导出-20261212.md")
        try check(ConversationExport.filename(base: "示例-开发-收藏", fileExtension: "md", date: day)
                  == "示例-开发-收藏-20261212.md")
    }

    func turnElapsedStrings() throws {
        // 执行中计时：60 秒内只显示秒，60 秒以上显示分和秒，1 小时以上显示小时和分。
        let start = Date(timeIntervalSince1970: 0)
        try check(RelayTime.elapsedString(from: start, now: start) == "0 秒")
        try check(RelayTime.elapsedString(from: start, now: start.addingTimeInterval(45)) == "45 秒")
        try check(RelayTime.elapsedString(from: start, now: start.addingTimeInterval(75)) == "1 分 15 秒")
        try check(RelayTime.elapsedString(from: start, now: start.addingTimeInterval(3665)) == "1 小时 1 分")
        // 结束时间早于开始时间不显示负数。
        try check(RelayTime.elapsedString(from: start, now: start.addingTimeInterval(-10)) == "0 秒")
    }

    func keyboardShortcutsList() throws {
        // 快捷键一览：每条都有按键和说明，ID 不重复，⌘F 搜索和 ⌘K 切换都在表里。
        let items = KeyboardShortcuts.all
        try check(!items.isEmpty)
        try check(items.allSatisfy { !$0.keys.isEmpty && !$0.action.isEmpty })
        try check(Set(items.map(\.id)).count == items.count)
        try check(items.contains { $0.keys == "⌘F" && $0.action.contains("搜索") })
        try check(items.contains { $0.keys == "⌘K" && $0.action.contains("切换") })
        try check(items.contains { $0.keys == "⌘." && $0.action.contains("停止") })
        try check(items.contains { $0.keys == "⌘⇧T" && $0.action.contains("待确认") })
        try check(items.contains { $0.keys == "⌘N" && $0.action.contains("新建对话分支") })
        try check(items.contains { $0.keys == "⇧⌘N" && $0.action.contains("新建项目") })
        try check(items.contains { $0.keys == "⌘L" && $0.action.contains("聚焦输入框") })
        try check(items.contains { $0.keys == "⌘⌥I" && $0.action.contains("交接面板") })
        try check(items.contains { $0.keys == "⌘B" && $0.action.contains("侧边栏") })
    }

    func keyboardShortcutsFilterMatchesKeysAndAction() throws {
        // 快捷键一览搜索：按动作或按键筛，空查询返回全部，不区分大小写；
        // 筛不到时是空列表，界面写明没有匹配。
        try check(KeyboardShortcuts.filter(query: "").count == KeyboardShortcuts.all.count)
        try check(KeyboardShortcuts.filter(query: "  ").count == KeyboardShortcuts.all.count)
        try check(KeyboardShortcuts.filter(query: "停止").map(\.keys) == ["⌘.", "⌘⌥."])
        try check(KeyboardShortcuts.filter(query: "⌘K").map(\.id) == ["switcher", "copy-role-overdue-pending", "next-unchecked-role"])
        try check(KeyboardShortcuts.filter(query: "esc").map(\.id) == ["escape"])
        try check(KeyboardShortcuts.filter(query: "搜索").contains { $0.id == "search" })
        try check(KeyboardShortcuts.filter(query: "没有这个键xyz").isEmpty)
    }

    func keyboardShortcutsTextListsKeysAndActions() throws {
        // 快捷键表复制成纯文本：标题行加每条“按键 — 动作”一行；
        // 筛出来的子集只写子集，空列表只剩标题行。
        let all = KeyboardShortcuts.text(items: KeyboardShortcuts.all)
        let lines = all.split(separator: "\n").map(String.init)
        try check(lines.count == KeyboardShortcuts.all.count + 1)
        try check(lines.first == "DevRelay 快捷键一览")
        try check(lines.contains("⌘F — 在对话内搜索"))
        try check(lines.contains("⌘. — 停止当前轮次"))
        let subset = KeyboardShortcuts.text(items: KeyboardShortcuts.filter(query: "停止"))
        try check(subset == "DevRelay 快捷键一览\n⌘. — 停止当前轮次\n⌘⌥. — 停止全部轮次")
        try check(KeyboardShortcuts.text(items: []) == "DevRelay 快捷键一览")
    }

    func keyboardShortcutsLineMatchesText() throws {
        // 复制单条快捷键：和整份表同一口径，“按键 — 动作”一行；
        // 整份表就是标题行加单行拼起来的，两处不会对不上。
        let item = KeyboardShortcuts.all[0]
        try check(KeyboardShortcuts.line(item: item) == "⌘F — 在对话内搜索")
        try check(KeyboardShortcuts.text(items: [item])
            == "DevRelay 快捷键一览\n" + KeyboardShortcuts.line(item: item))
    }

    func projectAdjacentIndexWrapsAround() throws {
        // 项目切换快捷键的下标：首尾相接循环；没项目或只有一个项目时不切；
        // 没选中时往后到第一个、往前到最后一个。
        try check(RelayStore.adjacentProjectIndex(count: 0, current: nil, step: 1) == nil)
        try check(RelayStore.adjacentProjectIndex(count: 1, current: 0, step: 1) == nil)
        try check(RelayStore.adjacentProjectIndex(count: 3, current: 0, step: -1) == 2)
        try check(RelayStore.adjacentProjectIndex(count: 3, current: 2, step: 1) == 0)
        try check(RelayStore.adjacentProjectIndex(count: 3, current: 1, step: 1) == 2)
        try check(RelayStore.adjacentProjectIndex(count: 3, current: nil, step: 1) == 0)
        try check(RelayStore.adjacentProjectIndex(count: 3, current: nil, step: -1) == 2)
        try check(KeyboardShortcuts.all.contains { $0.keys == "⌘⌥←" && $0.action.contains("上一个项目") })
        try check(KeyboardShortcuts.all.contains { $0.keys == "⌘⌥→" && $0.action.contains("下一个项目") })
    }

    func projectSwitchShortcutsMoveBetweenProjects() throws {
        // 项目切换真的切过去：两个项目时 ⌘⌥→ 从 B 切到 A，再 ⌘⌥← 切回 B。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "项目 A", directory: directory.path)
        let projectA = try require(store.project)
        store.addProject(name: "项目 B", directory: directory.path)
        let projectB = try require(store.project)
        try check(store.selectedProjectID == projectB.id)
        store.selectAdjacentProject(step: 1)
        try check(store.selectedProjectID == projectA.id)
        store.selectAdjacentProject(step: -1)
        try check(store.selectedProjectID == projectB.id)
    }

    func selectProjectByNumberJumpsAndIgnoresOutOfRange() throws {
        // 按序号切项目：⌘1、⌘2 直接跳到第几个项目，序号超出项目数
        // 或为负时什么都不做；快捷键一览里登记了这一条。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let dirA = directory.appending(path: "a")
        let dirB = directory.appending(path: "b")
        try FileManager.default.createDirectory(at: dirA, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "项目 A", directory: dirA.path)
        let projectA = try require(store.project)
        store.addProject(name: "项目 B", directory: dirB.path)
        let projectB = try require(store.project)
        try check(store.selectedProjectID == projectB.id)
        store.selectProject(at: 0)
        try check(store.selectedProjectID == projectA.id)
        store.selectProject(at: 1)
        try check(store.selectedProjectID == projectB.id)
        store.selectProject(at: 2)
        try check(store.selectedProjectID == projectB.id)
        store.selectProject(at: -1)
        try check(store.selectedProjectID == projectB.id)
        try check(KeyboardShortcuts.all.contains { $0.keys == "⌘1 – ⌘9" })
    }

    func selectAdjacentRoleCyclesSidebarOrder() throws {
        // 上下切分支：按侧边栏顺序循环（置顶的排前面），首尾相接；
        // 已归档的分支不参与切换；快捷键一览里登记了这两条。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        // 测试置顶后侧边栏顺序是测试、主业务、开发。
        store.togglePin(tester.id)
        try check(store.switchableRoles.map(\.id) == [tester.id, business.id, developer.id])
        try check(store.canSelectAdjacentRole)
        store.selectRole(business.id)
        store.selectAdjacentRole(step: 1)
        try check(store.selectedRoleID == developer.id)
        store.selectAdjacentRole(step: 1)
        try check(store.selectedRoleID == tester.id)
        store.selectAdjacentRole(step: -1)
        try check(store.selectedRoleID == developer.id)
        // 开发归档后只剩测试、主业务两支来回切，归档的不跳进去。
        store.archiveRole(developer.id)
        try check(store.switchableRoles.map(\.id) == [tester.id, business.id])
        store.selectRole(business.id)
        store.selectAdjacentRole(step: 1)
        try check(store.selectedRoleID == tester.id)
        try check(KeyboardShortcuts.all.contains { $0.keys == "⌘⌥↑" && $0.action.contains("上一个分支") })
        try check(KeyboardShortcuts.all.contains { $0.keys == "⌘⌥↓" && $0.action.contains("下一个分支") })
    }

    func deleteRoleCancelsPendingCardsAndKeepsSent() async throws {
        // 删除分支：主业务删不掉，不存在的删不掉；删开发分支时，它名下待确认
        // 的卡一起撤销，已送达的卡保留，当前选中切回主业务。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { role, _, _, _, _ in
            AgentReply(text: role.kind == .developer ? "已实现。" : "已核对。")
        }
        store.addProject(name: "示例", directory: directory.path)
        store.addRole(kind: .developer, name: "开发")
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "落地登录", brief: "实现登录表单"))
        let task = try require(store.project?.cards.first)
        store.confirmCard(task.id)
        store.confirmCard(task.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .sent)
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "第二任务", brief: "再做一个"))
        try check(store.deleteRole(business.id) == false)
        try check(store.deleteRole(UUID()) == false)
        store.selectRole(developer.id)
        try check(store.deleteRole(developer.id))
        let project = try require(store.project)
        try check(project.role(developer.id) == nil)
        try check(project.cards.first { $0.title == "落地登录" }?.status == .sent)
        try check(project.cards.first { $0.title == "第二任务" }?.status == .cancelled)
        try check(project.cards.first { $0.kind == .result }?.status == .cancelled)
        try check(project.cards.first { $0.title == "第二任务" }?.updated != nil)
        try check(store.selectedRoleID == business.id)
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.project?.role(developer.id) == nil)
        try check(reopened.project?.cards.first { $0.title == "第二任务" }?.status == .cancelled)
    }

    func deleteRoleBlocksWhileCardIsSending() async throws {
        // 正在发送中的交接不能删来源分支：回传卡正在往主业务发时，开发分支
        // 本身没在执行，但删了它，轮次结束就没地方回写了；等发完再删就没事。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { role, _, _, _, _ in
            if role.kind == .business { try await Task.sleep(for: .milliseconds(300)) }
            return AgentReply(text: role.kind == .developer ? "已实现。" : "已核对。")
        }
        store.addProject(name: "示例", directory: directory.path)
        store.addRole(kind: .developer, name: "开发")
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "落地登录", brief: "实现登录表单"))
        let task = try require(store.project?.cards.first)
        store.confirmCard(task.id)
        store.confirmCard(task.id)
        try await waitForTurns(store)
        let result = try require(store.project?.cards.first { $0.kind == .result })
        store.confirmCard(result.id)
        for _ in 0..<200 {
            if store.isRunning(business.id) { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.isRunning(business.id))
        try check(store.project?.cards.first { $0.id == result.id }?.status == .sending)
        try check(store.deleteRole(developer.id) == false)
        try check(store.errorMessage?.contains("正在发送中") == true)
        try await waitForTurns(store)
        // 回传卡发完后自己是已送达，原任务卡才变已回传（finish 里 markOriginal 打的）：
        // 之前这里错写成回传卡变已回传，CI 一直卡在这一行。
        try check(store.project?.cards.first { $0.id == result.id }?.status == .sent)
        try check(store.project?.cards.first { $0.id == task.id }?.status == .returned)
        try check(store.deleteRole(developer.id))
    }

    func projectOrderingMovesAndPersists() throws {
        // 项目排序：上移/下移一位，挪出范围和不存在的项目原样返回；
        // store 挪完写盘，重启后顺序还在，当前选中的项目不变。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        var dirs: [URL] = []
        for name in ["a", "b", "c"] {
            let dir = directory.appending(path: name)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            dirs.append(dir)
        }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "项目 A", directory: dirs[0].path)
        store.addProject(name: "项目 B", directory: dirs[1].path)
        store.addProject(name: "项目 C", directory: dirs[2].path)
        let ids = store.data.projects.map(\.id)
        try check(ids.count == 3)
        // 纯函数：中间的上移、下移，头尾挪出范围，不存在的 id、offset 0。
        try check(ProjectOrdering.moved(projects: store.data.projects, id: ids[1], offset: -1).map(\.id)
                  == [ids[1], ids[0], ids[2]])
        try check(ProjectOrdering.moved(projects: store.data.projects, id: ids[1], offset: 1).map(\.id)
                  == [ids[0], ids[2], ids[1]])
        try check(ProjectOrdering.moved(projects: store.data.projects, id: ids[0], offset: -1).map(\.id) == ids)
        try check(ProjectOrdering.moved(projects: store.data.projects, id: ids[2], offset: 1).map(\.id) == ids)
        try check(ProjectOrdering.moved(projects: store.data.projects, id: UUID(), offset: 1).map(\.id) == ids)
        try check(ProjectOrdering.moved(projects: store.data.projects, id: ids[1], offset: 0).map(\.id) == ids)
        // store：把 C 连挪两次到最前面，选中仍是 C，重启后顺序还在。
        store.moveProject(ids[2], offset: -1)
        store.moveProject(ids[2], offset: -1)
        try check(store.data.projects.map(\.id) == [ids[2], ids[0], ids[1]])
        try check(store.selectedProjectID == ids[2])
        // 已经在最前面再上移不动。
        store.moveProject(ids[2], offset: -1)
        try check(store.data.projects.map(\.id) == [ids[2], ids[0], ids[1]])
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.data.projects.map(\.id) == [ids[2], ids[0], ids[1]])
    }

    func deleteProjectSwitchesToRemainingProject() throws {
        // 删除项目：删 A 后切到 B，删 B 后回到空工作台，不存在的删不掉。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let dirA = directory.appending(path: "a")
        let dirB = directory.appending(path: "b")
        try FileManager.default.createDirectory(at: dirA, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "项目 A", directory: dirA.path)
        let projectA = try require(store.project)
        store.addProject(name: "项目 B", directory: dirB.path)
        let projectB = try require(store.project)
        try check(store.deleteProject(UUID()) == false)
        try check(store.deleteProject(projectA.id))
        try check(store.data.projects.map(\.id) == [projectB.id])
        try check(store.selectedProjectID == projectB.id)
        try check(store.data.lastProject == projectB.id)
        try check(store.deleteProject(projectB.id))
        try check(store.data.projects.isEmpty)
        try check(store.selectedProjectID == nil)
        try check(store.selectedRoleID == nil)
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.data.projects.isEmpty)
    }

    func projectDeleteMessageCountsBranchesMessagesAndCards() throws {
        // 删除项目确认框写清数量：删项目是最狠的操作，光说“全部删掉”
        // 不够，分支数、消息数、交接卡数都写出来，点下去之前心里有数。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessage("核对退款规则", to: business.id, in: &project)
        addMessage("已核对。", to: developer.id, in: &project, isUser: false)
        project.cards.append(RelayCard(source: business.id, target: developer.id,
                                       title: "落地登录", brief: "实现登录表单"))
        try check(ProjectDelete.message(for: project)
            == "会删除「示例」的全部分支（共 3 个）、对话（共 2 条消息）和交接记录（共 1 张）。附件文件和本地数据目录不动。")
    }

    func projectOverviewSummaryCounts() throws {
        // 项目设置里的概览一行：分支、消息、交接卡数和待确认数
        // 写清；有已归档分支时注明，没有待确认时不写多余的一段。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessage("核对退款规则", to: business.id, in: &project)
        addMessage("已核对。", to: developer.id, in: &project, isUser: false)
        project.cards.append(RelayCard(source: business.id, target: developer.id,
                                       title: "落地登录", brief: "实现登录表单"))
        var sent = RelayCard(source: business.id, target: developer.id,
                             title: "补测试", brief: "补登录测试")
        sent.status = .sent
        project.cards.append(sent)
        try check(ProjectOverview.summary(for: project)
            == "3 个分支 · 2 条消息 · 2 张交接卡 · 1 张待确认")
        var tester = try require(project.roles.first { $0.kind == .tester })
        tester.archived = true
        project.roles.replaceByID(tester)
        project.cards.removeAll { $0.status == .pending }
        try check(ProjectOverview.summary(for: project)
            == "3 个分支（含已归档 1 个） · 2 条消息 · 1 张交接卡")
    }

    func clearConversationMessageWarnsAboutStarred() throws {
        // 清空对话确认框写清收藏数：收藏的消息是对话里的要点，清空会
        // 一起删掉；有收藏时补一句，没有时不写多余的话。
        try check(ClearConversation.message(roleName: "开发", messageCount: 12, starredCount: 2)
            == "会删除「开发」当前对话里的全部消息（共 12 条）。其中 2 条已收藏，也会一起删掉。选「保留收藏并清空」可把已收藏的消息留下来。归档的旧会话记录不受影响，换个会话绑定还能再读回来。")
        try check(ClearConversation.message(roleName: "开发", messageCount: 12, starredCount: 0)
            == "会删除「开发」当前对话里的全部消息（共 12 条）。归档的旧会话记录不受影响，换个会话绑定还能再读回来。")
    }

    func runningCountCountsRunningRolesInProject() async throws {
        // 项目菜单行显示执行中：数的是这个项目里正在跑的分支，
        // 别的项目和不存在的项目都是 0，跑完归零。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let dirA = directory.appending(path: "a")
        let dirB = directory.appending(path: "b")
        try FileManager.default.createDirectory(at: dirA, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            try await Task.sleep(for: .milliseconds(500))
            return AgentReply(text: "已核对。")
        }
        store.addProject(name: "项目 A", directory: dirA.path)
        let projectA = try require(store.project)
        store.addProject(name: "项目 B", directory: dirB.path)
        let projectB = try require(store.project)
        try check(store.runningCount(in: projectA.id) == 0)
        try check(store.runningCount(in: UUID()) == 0)
        // 在项目 B 的主业务发一句，跑起来后 B 是 1、A 还是 0。
        let businessB = try require(projectB.business)
        try check(store.send("你好"))
        for _ in 0..<200 {
            if store.isRunning(businessB.id) { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.runningCount(in: projectB.id) == 1)
        try check(store.runningCount(in: projectA.id) == 0)
        store.cancelTurn(for: businessB.id)
        try await waitForTurns(store)
        try check(store.runningCount(in: projectB.id) == 0)
    }

    func cancelAllTurnsStopsEveryRunningRole() async throws {
        // 停止全部轮次：两个项目各有一轮在跑时一次全停，总数归零；
        // 没在跑时调用什么都不做。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let dirA = directory.appending(path: "a")
        let dirB = directory.appending(path: "b")
        try FileManager.default.createDirectory(at: dirA, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            try await Task.sleep(for: .milliseconds(500))
            return AgentReply(text: "已核对。")
        }
        store.addProject(name: "项目 A", directory: dirA.path)
        let projectA = try require(store.project)
        store.addProject(name: "项目 B", directory: dirB.path)
        let projectB = try require(store.project)
        try check(store.runningTotalCount == 0)
        store.cancelAllTurns()
        try check(store.runningTotalCount == 0)
        // 两个项目的主业务各发一句，都跑起来后总数是 2。
        store.selectProject(projectA.id)
        try check(store.send("甲的口令"))
        store.selectProject(projectB.id)
        try check(store.send("乙的口令"))
        for _ in 0..<200 {
            if store.runningTotalCount == 2 { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.runningTotalCount == 2)
        store.cancelAllTurns()
        for _ in 0..<200 {
            if store.runningTotalCount == 0 { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.runningTotalCount == 0)
        try check(store.runningCount(in: projectA.id) == 0)
        try check(store.runningCount(in: projectB.id) == 0)
    }

    func deleteProjectBlocksWhileRunning() async throws {
        // 项目里有分支正在执行时不能删项目：先等它跑完或取消，删的按钮才放开。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in
            try await Task.sleep(for: .milliseconds(500))
            return AgentReply(text: "已核对。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        try check(store.send("你好"))
        for _ in 0..<200 {
            if store.isRunning(business.id) { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.isRunning(business.id))
        try check(store.deleteProject(project.id) == false)
        store.cancelTurn(for: business.id)
        try await waitForTurns(store)
        try check(store.deleteProject(project.id))
    }

    func clearMessagesKeepsArchives() throws {
        // 清空对话：当前消息清掉，未读数归零；归档的旧会话记录保留，
        // 换个会话绑定还能再读回来；不存在的分支清不掉。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        var project = RelayProject(name: "示例", directory: directory.path)
        var business = try require(project.business)
        business.messages = [
            RelayMessage(isUser: true, text: "先聊这个"),
            RelayMessage(isUser: false, text: "好的"),
        ]
        business.readCount = 3
        business.conversationArchives = ["compatible:http://localhost:8080/v1|older-model": [
            RelayMessage(isUser: false, text: "保留旧对话")
        ]]
        project.roles = [business]
        try JSONEncoder().encode(RelayData(projects: [project], lastProject: project.id)).write(to: storage)
        let store = RelayStore(dataURL: storage)
        try check(store.clearMessages(for: UUID()) == false)
        try check(store.clearMessages(for: business.id))
        let cleared = try require(store.project?.role(business.id))
        try check(cleared.messages.isEmpty)
        try check(cleared.readCount == 0)
        try check(cleared.conversationArchives?["compatible:http://localhost:8080/v1|older-model"]?
            .first?.text == "保留旧对话")
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.project?.role(business.id)?.messages.isEmpty == true)
    }

    func clearMessagesKeepsStarredWhenAsked() throws {
        // 清空对话保留收藏：星标的消息是对话里的要点，清空时留下来，
        // 未读数按留下的条数算；不保留时全部清掉，和以前一样。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        var project = RelayProject(name: "示例", directory: directory.path)
        var business = try require(project.business)
        business.messages = [
            RelayMessage(isUser: true, text: "先聊这个"),
            RelayMessage(isUser: false, text: "要点", starred: true),
            RelayMessage(isUser: false, text: "好的"),
        ]
        business.readCount = 3
        project.roles = [business]
        try JSONEncoder().encode(RelayData(projects: [project], lastProject: project.id)).write(to: storage)
        let store = RelayStore(dataURL: storage)
        try check(store.clearMessages(for: business.id, keepStarred: true))
        let kept = try require(store.project?.role(business.id))
        try check(kept.messages.map(\.text) == ["要点"])
        try check(kept.readCount == 1)
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.project?.role(business.id)?.messages.map(\.text) == ["要点"])
        try check(store.clearMessages(for: business.id))
        try check(store.project?.role(business.id)?.messages.isEmpty == true)
        try check(store.project?.role(business.id)?.readCount == 0)
    }

    func cardExportMarkdownListsStatusRouteAndBrief() throws {
        // 导出交接记录：标题、总数、每张卡的状态、路由、口令、验收都在里面；
        // 口令或验收为空时不写空行；来源或接收分支没了时显示“来源分支”。
        let source = UUID()
        let target = UUID()
        let cards = [
            RelayCard(source: source, target: target, title: "落地登录", brief: "实现登录表单",
                      acceptance: "支持键盘提交", status: .pending),
            RelayCard(source: source, target: target, title: "空口令", brief: "", status: .sent),
        ]
        let text = CardExport.markdown(projectName: "示例", cards: cards,
                                       roleName: { $0 == source ? "主业务" : $0 == target ? "开发" : nil })
        try check(text.hasPrefix("# 示例 — 交接记录"))
        try check(text.contains("共 2 张卡片"))
        try check(text.contains("## 落地登录"))
        try check(text.contains("- 状态：待确认"))
        try check(text.contains("- 状态：已送达"))
        try check(text.contains("- 路由：主业务 → 开发"))
        try check(text.contains("- 创建："))
        try check(text.contains("- 口令：实现登录表单"))
        try check(text.contains("- 验收：支持键盘提交"))
        try check(!text.contains("- 口令：\n"))
        let unknown = CardExport.markdown(projectName: "示例", cards: cards, roleName: { _ in nil })
        try check(unknown.contains("- 路由：来源分支 → 接收分支"))
        let empty = CardExport.markdown(projectName: "示例", cards: [], roleName: { _ in nil })
        try check(empty.contains("共 0 张卡片"))
        try check(!empty.contains("## "))
    }

    func branchAttachmentsFilterSplitsImagesAndFiles() throws {
        // 附件按类型筛选：图片是 isImage 的，其余是文件；全部不限制；空列表全是空。
        let messages = [
            RelayMessage(isUser: true, text: "图", attachments: [RelayAttachment(name: "a.png", isImage: true)]),
            RelayMessage(isUser: false, text: "文", attachments: [RelayAttachment(name: "b.pdf", isImage: false)]),
        ]
        let entries = BranchAttachments.collect(from: messages)
        try check(BranchAttachments.filter(entries: entries, kind: .all).count == 2)
        try check(BranchAttachments.filter(entries: entries, kind: .images).map(\.attachment.name) == ["a.png"])
        try check(BranchAttachments.filter(entries: entries, kind: .files).map(\.attachment.name) == ["b.pdf"])
        try check(BranchAttachments.filter(entries: [], kind: .images).isEmpty)
    }

    func branchAttachmentsFilterBySender() throws {
        // 附件按发送者筛选：我发的是用户消息带的，AI 发的是回复带的；
        // 全部不限制；和类型筛选叠加用。
        let messages = [
            RelayMessage(isUser: true, text: "图", attachments: [RelayAttachment(name: "需求.png", isImage: true)]),
            RelayMessage(isUser: false, text: "文", attachments: [RelayAttachment(name: "报告.pdf", isImage: false)]),
            RelayMessage(isUser: false, text: "图", attachments: [RelayAttachment(name: "效果.png", isImage: true)]),
        ]
        let entries = BranchAttachments.collect(from: messages)
        try check(BranchAttachments.filter(entries: entries, sender: .all).count == 3)
        try check(BranchAttachments.filter(entries: entries, sender: .mine).map(\.attachment.name) == ["需求.png"])
        try check(BranchAttachments.filter(entries: entries, sender: .ai).map(\.attachment.name) == ["报告.pdf", "效果.png"])
        let aiImages = BranchAttachments.filter(
            entries: BranchAttachments.filter(entries: entries, sender: .ai), kind: .images)
        try check(aiImages.map(\.attachment.name) == ["效果.png"])
        try check(BranchAttachments.filter(entries: [], sender: .mine).isEmpty)
    }

    func branchAttachmentsSearchByName() throws {
        // 附件按文件名搜索：空查询返回全部，不区分大小写；和类型筛选叠加用。
        let messages = [
            RelayMessage(isUser: true, text: "图", attachments: [RelayAttachment(name: "登录流程.png", isImage: true)]),
            RelayMessage(isUser: false, text: "文", attachments: [RelayAttachment(name: "需求说明.PDF", isImage: false)]),
            RelayMessage(isUser: true, text: "图", attachments: [RelayAttachment(name: "登录报错.png", isImage: true)]),
        ]
        let entries = BranchAttachments.collect(from: messages)
        try check(BranchAttachments.search(entries: entries, query: "").count == 3)
        try check(BranchAttachments.search(entries: entries, query: "登录").map(\.attachment.name) == ["登录流程.png", "登录报错.png"])
        try check(BranchAttachments.search(entries: entries, query: "pdf").map(\.attachment.name) == ["需求说明.PDF"])
        try check(BranchAttachments.search(entries: entries, query: "没有这个文件").isEmpty)
        let images = BranchAttachments.filter(entries: entries, kind: .images)
        try check(BranchAttachments.search(entries: images, query: "登录").count == 2)
        try check(BranchAttachments.search(entries: images, query: "PDF").isEmpty)
    }

    func cardReviewNextPendingMovesThroughPendingCards() throws {
        // 逐张审卡：按待确认顺序往后跳，最后一张没有下一张，当前不在列表里
        // 时从第一张开始，空列表也没有下一张。
        let first = RelayCard(source: UUID(), target: UUID(), title: "一", brief: "一")
        let second = RelayCard(source: UUID(), target: UUID(), title: "二", brief: "二")
        let third = RelayCard(source: UUID(), target: UUID(), title: "三", brief: "三")
        let pending = [first, second, third]
        try check(CardReview.nextPending(after: first.id, in: pending) == second.id)
        try check(CardReview.nextPending(after: second.id, in: pending) == third.id)
        try check(CardReview.nextPending(after: third.id, in: pending) == nil)
        try check(CardReview.nextPending(after: UUID(), in: pending) == first.id)
        try check(CardReview.nextPending(after: first.id, in: []) == nil)
    }

    func cardReviewPreviousPendingWalksBack() throws {
        // 回看上一张待确认：按待确认顺序往回跳，第一张没有上一张，
        // 当前不在列表里（从记录里打开）也没有，空列表同样没有。
        let first = RelayCard(source: UUID(), target: UUID(), title: "一", brief: "一")
        let second = RelayCard(source: UUID(), target: UUID(), title: "二", brief: "二")
        let third = RelayCard(source: UUID(), target: UUID(), title: "三", brief: "三")
        let pending = [first, second, third]
        try check(CardReview.previousPending(before: third.id, in: pending) == second.id)
        try check(CardReview.previousPending(before: second.id, in: pending) == first.id)
        try check(CardReview.previousPending(before: first.id, in: pending) == nil)
        try check(CardReview.previousPending(before: UUID(), in: pending) == nil)
        try check(CardReview.previousPending(before: third.id, in: []) == nil)
    }

    func turnDurationStrings() throws {
        // 上一轮用时文案：60 秒内只显示秒，60 秒以上显示分和秒，1 小时以上显示小时和分。
        try check(RelayTime.durationString(seconds: 0) == "0 秒")
        try check(RelayTime.durationString(seconds: 45) == "45 秒")
        try check(RelayTime.durationString(seconds: 75) == "1 分 15 秒")
        try check(RelayTime.durationString(seconds: 3665) == "1 小时 1 分")
        try check(RelayTime.durationString(seconds: -10) == "0 秒")
        // 执行中计时和上一轮用时共用同一份文案，改一处两处都对。
        let start = Date(timeIntervalSince1970: 0)
        try check(RelayTime.elapsedString(from: start, now: start.addingTimeInterval(75)) == "1 分 15 秒")
    }

    func turnDurationIsRecordedAfterSuccessfulTurn() async throws {
        // 上一轮用时：轮次成功跑完才记，失败和中止不记；只记内存，不进磁盘。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已完成。") }
        store.addProject(name: "示例", directory: directory.path)
        let roleID = try require(store.role?.id)
        try check(store.lastTurnDuration[roleID] == nil)
        try check(store.send("做完发我"))
        try await waitForTurns(store)
        let duration = try require(store.lastTurnDuration[roleID])
        try check(duration >= 0)
    }

    func conversationExportIncludesRelatedCards() throws {
        // 导出对话附带交接卡：只列来源或接收是这个分支的卡，状态、路由、口令都在；
        // 和这个分支无关的卡不列；没有相关卡时不写这一节。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let messages = [RelayMessage(isUser: true, text: "开工")]
        let related = RelayCard(source: business.id, target: developer.id,
                                title: "落地登录", brief: "实现登录表单")
        let unrelated = RelayCard(source: UUID(), target: UUID(), title: "别家的卡", brief: "别家")
        let cards = [related, unrelated]
        let roleName = { (id: UUID) in project.role(id)?.name ?? "" }
        let markdown = ConversationExport.markdown(projectName: project.name, role: business,
                                                   messages: messages, displayText: \.text,
                                                   cards: cards, roleName: roleName)
        try check(markdown.contains("## 交接卡"))
        try check(markdown.contains("[待确认] 落地登录（主业务 → 开发）"))
        try check(markdown.contains("口令：实现登录表单"))
        try check(!markdown.contains("别家的卡"))
        let text = ConversationExport.plainText(projectName: project.name, role: business,
                                                messages: messages, displayText: \.text,
                                                cards: cards, roleName: roleName)
        try check(text.contains("交接卡："))
        try check(text.contains("[待确认] 落地登录"))
        let json = ConversationExport.json(projectName: project.name, role: business,
                                           messages: messages, displayText: \.text,
                                           cards: cards, roleName: roleName)
        struct Decoded: Decodable {
            struct Card: Decodable {
                var title: String
                var status: String
                var source: String
                var target: String
            }
            var cards: [Card]
        }
        let decoded = try JSONDecoder().decode(Decoded.self, from: json.data(using: .utf8)!)
        try check(decoded.cards.count == 1)
        try check(decoded.cards.first?.title == "落地登录")
        try check(decoded.cards.first?.status == "待确认")
        try check(decoded.cards.first?.source == "主业务")
        try check(decoded.cards.first?.target == "开发")
        // 没有相关卡时不写交接卡一节，旧导出行为不变。
        let empty = ConversationExport.markdown(projectName: project.name, role: business,
                                                messages: messages, displayText: \.text)
        try check(!empty.contains("交接卡"))
    }

    func conversationExportCardSectionIncludesAcceptanceAndNote() throws {
        // 导出对话的交接卡附带验收条件与备注：只写标题和口令，复盘的人看不出
        // 这张卡做到什么程度算完、又为什么先不确认；勾选状态一起带上。
        // Markdown、纯文本、JSON 三处都要有，验收为空、备注为空时不写多余行。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let messages = [RelayMessage(isUser: true, text: "开工")]
        var card = RelayCard(source: business.id, target: developer.id,
                             title: "落地登录", brief: "实现登录表单",
                             acceptance: "- 登录成功进首页\n- 错密码有提示")
        card.checkedAcceptance = [0]
        card.note = "等老王确认再发"
        let cards = [card]
        let roleName = { (id: UUID) in project.role(id)?.name ?? "" }
        let markdown = ConversationExport.markdown(projectName: project.name, role: business,
                                                   messages: messages, displayText: \.text,
                                                   cards: cards, roleName: roleName)
        try check(markdown.contains("[x] 登录成功进首页"))
        try check(markdown.contains("[ ] 错密码有提示"))
        try check(markdown.contains("备注：等老王确认再发"))
        let text = ConversationExport.plainText(projectName: project.name, role: business,
                                                messages: messages, displayText: \.text,
                                                cards: cards, roleName: roleName)
        try check(text.contains("[x] 登录成功进首页"))
        try check(text.contains("备注：等老王确认再发"))
        let json = ConversationExport.json(projectName: project.name, role: business,
                                           messages: messages, displayText: \.text,
                                           cards: cards, roleName: roleName)
        struct Decoded: Decodable {
            struct Card: Decodable {
                var brief: String
                var acceptance: [String]
                var checkedAcceptance: [Int]
                var note: String
            }
            var cards: [Card]
        }
        let decoded = try JSONDecoder().decode(Decoded.self, from: json.data(using: .utf8)!)
        try check(decoded.cards.first?.brief == "实现登录表单")
        try check(decoded.cards.first?.acceptance == ["登录成功进首页", "错密码有提示"])
        try check(decoded.cards.first?.checkedAcceptance == [0])
        try check(decoded.cards.first?.note == "等老王确认再发")
        let html = ConversationExport.html(projectName: project.name, role: business,
                                           messages: messages, displayText: \.text,
                                           cards: cards, roleName: roleName)
        try check(html.contains("[x] 登录成功进首页"))
        try check(html.contains("备注：等老王确认再发"))
    }

    func sendQueueCapsAtFiveAndKeepsOrder() throws {
        // 排队：先进先出，最多 5 条，满了不再收；空队列没有下一条。
        var queue: [QueuedMessage] = []
        for index in 1...5 {
            queue = try require(SendQueue.enqueue(
                QueuedMessage(text: "第\(index)句", files: [], handoffTargets: []), into: queue))
        }
        try check(queue.count == 5)
        try check(SendQueue.enqueue(QueuedMessage(text: "第6句", files: [], handoffTargets: []),
                                    into: queue) == nil)
        let (first, rest) = try require(SendQueue.dequeue(from: queue))
        try check(first.text == "第1句")
        try check(rest.count == 4)
        try check(SendQueue.dequeue(from: []) == nil)
    }

    func sendQueueMovedReorders() throws {
        // 排队调序：往前挪一位先发、往后挪一位晚发；挪出范围原样
        // 返回，不丢消息也不报错；挪完的顺序就是发送顺序。
        let queue = ["第一句", "第二句", "第三句"].map {
            QueuedMessage(text: $0, files: [], handoffTargets: [])
        }
        try check(SendQueue.moved(queue, from: 2, by: -1).map(\.text)
                  == ["第一句", "第三句", "第二句"])
        try check(SendQueue.moved(queue, from: 0, by: 1).map(\.text)
                  == ["第二句", "第一句", "第三句"])
        try check(SendQueue.moved(queue, from: 0, by: -1).map(\.text)
                  == ["第一句", "第二句", "第三句"])
        try check(SendQueue.moved(queue, from: 2, by: 1).map(\.text)
                  == ["第一句", "第二句", "第三句"])
        try check(SendQueue.moved(queue, from: 5, by: -1).count == 3)
        try check(SendQueue.moved([], from: 0, by: 1).isEmpty)
        // 连挪两次能把最后一条挪到最前面，下一条发出去的就是它。
        let promoted = SendQueue.moved(SendQueue.moved(queue, from: 2, by: -1),
                                       from: 1, by: -1)
        try check(promoted.map(\.text) == ["第三句", "第一句", "第二句"])
        try check(SendQueue.dequeue(from: promoted)?.0.text == "第三句")
    }

    func sendQueueTextCopiesAllQueued() throws {
        // 排队条复制全部：一行一条、按发送顺序，纯附件消息写“附件消息”
        // 占位；全是纯附件或队列为空时为空串，界面不给复制入口。
        let queue = ["第一句", "", "第三句"].map {
            QueuedMessage(text: $0, files: [], handoffTargets: [])
        }
        try check(SendQueue.text(of: queue) == "第一句\n附件消息\n第三句")
        try check(SendQueue.text(of: [QueuedMessage(text: "", files: [], handoffTargets: [])]).isEmpty)
        try check(SendQueue.text(of: []).isEmpty)
    }

    func queuedMessageSendsAfterCurrentTurnFinishes() async throws {
        // 排队发送：第一轮还没跑完时发第二句，返回成功、进队列不丢；
        // 第一轮结束自动接着发，两句都发出去、顺序不变，队列清空。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let attempts = Attempts()
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in
            if await attempts.next() == 1 { try await Task.sleep(for: .milliseconds(300)) }
            return AgentReply(text: "已完成。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let projectID = try require(store.project?.id)
        let roleID = try require(store.role?.id)
        try check(store.send("第一句"))
        try check(store.isRunning(roleID))
        try check(store.send("第二句"))
        try check(store.queuedCount(for: roleID) == 1)
        let otherDirectory = directory.appending(path: "another-project")
        try FileManager.default.createDirectory(at: otherDirectory, withIntermediateDirectories: true)
        store.addProject(name: "另一项目", directory: otherDirectory.path)
        try check(store.project?.id != projectID)
        for _ in 0..<200 where store.isRunning(roleID) {
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(!store.isRunning(roleID))
        try check(store.project?.id != projectID)
        try check(store.queuedCount(for: roleID) == 0)
        let userMessages = store.data.projects.first(where: { $0.id == projectID })?.role(roleID)?.messages.filter(\.isUser) ?? []
        try check(userMessages.map(\.text) == ["第一句", "第二句"])
    }

    func sentMessageKeepsQuoteID() async throws {
        // 发送时带上引用 id：第一轮没跑完时发第二句，先进队列、引用 id
        // 记在队里，本轮结束发出去时用户消息上还带着，之后点“引用原文”
        // 才能跳回去；没带引用 id 的消息不带，芯片不乱显示。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let attempts = Attempts()
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in
            if await attempts.next() == 1 { try await Task.sleep(for: .milliseconds(300)) }
            return AgentReply(text: "已完成。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let roleID = try require(store.role?.id)
        try check(store.send("第一句"))
        let quotedID = try require(store.role?.messages.first?.id)
        try check(store.send("第二句", quoteID: quotedID))
        try check(store.queuedMessages[roleID]?.first?.quoteID == quotedID)
        try await waitForTurns(store)
        let userMessages = store.project?.role(roleID)?.messages.filter(\.isUser) ?? []
        try check(userMessages.map(\.text) == ["第一句", "第二句"])
        try check(userMessages.first?.quoteID == nil)
        try check(userMessages.last?.quoteID == quotedID)
    }

    func queuedMessageCanBeCancelledBeforeItSends() async throws {
        // 排队的消息还没轮到它时可以撤回：撤了之后本轮结束也不会再发。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let attempts = Attempts()
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in
            if await attempts.next() == 1 { try await Task.sleep(for: .milliseconds(300)) }
            return AgentReply(text: "已完成。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let roleID = try require(store.role?.id)
        try check(store.send("第一句"))
        try check(store.send("第二句"))
        try check(store.queuedCount(for: roleID) == 1)
        store.removeQueuedMessage(at: 0, for: roleID)
        try check(store.queuedCount(for: roleID) == 0)
        try await waitForTurns(store)
        let userMessages = store.project?.role(roleID)?.messages.filter(\.isUser) ?? []
        try check(userMessages.map(\.text) == ["第一句"])
    }

    func queuedMessageCanBeTakenBackForEditing() async throws {
        // 排队的纯文本消息可以填回输入框改：取走后不再排队，本轮结束
        // 也不会自动发；带附件、@ 交接目标或引用 id 的取不出来，
        // 免得填回去把那些东西丢掉。
        let plain = QueuedMessage(text: "改我", files: [], handoffTargets: [])
        try check(SendQueue.editableText(of: plain) == "改我")
        let withFile = QueuedMessage(
            text: "带附件", files: [RelayInputFile(
                attachment: RelayAttachment(name: "a.txt", isImage: false),
                url: URL(fileURLWithPath: "/tmp/a.txt"))],
            handoffTargets: [])
        try check(SendQueue.editableText(of: withFile) == nil)
        let withTarget = QueuedMessage(text: "@开发 看一下", files: [],
                                       handoffTargets: [RelayRole(kind: .developer)])
        try check(SendQueue.editableText(of: withTarget) == nil)
        let withQuote = QueuedMessage(text: "回这句", files: [], handoffTargets: [],
                                      quoteID: UUID())
        try check(SendQueue.editableText(of: withQuote) == nil)
        try check(SendQueue.editableText(of: QueuedMessage(
            text: "  ", files: [], handoffTargets: [])) == nil)

        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let attempts = Attempts()
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in
            if await attempts.next() == 1 { try await Task.sleep(for: .milliseconds(300)) }
            return AgentReply(text: "已完成。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let roleID = try require(store.role?.id)
        try check(store.send("第一句"))
        try check(store.send("第二句写错了"))
        try check(store.queuedCount(for: roleID) == 1)
        try check(store.takeQueuedMessageForEditing(at: 0, for: roleID) == "第二句写错了")
        try check(store.queuedCount(for: roleID) == 0)
        try check(store.takeQueuedMessageForEditing(at: 0, for: roleID) == nil)
        try await waitForTurns(store)
        let userMessages = store.project?.role(roleID)?.messages.filter(\.isUser) ?? []
        try check(userMessages.map(\.text) == ["第一句"])
    }

    func roleStatusShowsQueuedWhenNotRunning() throws {
        // 分支状态排队：没在跑、排了消息时显示排队；正在执行优先于排队显示；
        // 没排队、没在跑、没等回传就是空闲。
        let role = RelayRole(kind: .developer)
        let now = Date()
        try check(RoleStatus.status(for: role, running: false, startedAt: nil, cards: [],
                                    queuedCount: 2, now: now) == .queued(count: 2))
        let started = now.addingTimeInterval(-30)
        try check(RoleStatus.status(for: role, running: true, startedAt: started, cards: [],
                                    queuedCount: 2, now: now) == .running(startedAt: started))
        try check(RoleStatus.status(for: role, running: false, startedAt: nil, cards: [],
                                    queuedCount: 0, now: now) == .idle)
    }

    func markAllReadClearsUnreadForEveryRole() async throws {
        // 全部标为已读：消息送到没在看的分支攒了未读，一键清掉，不用逐个点开。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        let card = RelayCard(source: developer.id, target: business.id, title: "核对", brief: "核对一下")
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        store.confirmCard(saved.id)
        try await waitForTurns(store)
        try check(store.project?.role(business.id)?.unreadCount == 2)
        store.markAllRead()
        try check(store.project?.role(business.id)?.unreadCount == 0)
        try check(store.project?.role(developer.id)?.unreadCount == 0)
    }

    func markReadClearsUnreadForSingleRole() async throws {
        // 单个分支标为已读：只清这一个分支的未读角标，别的分支的提醒留着；
        // 不存在的分支 id 什么都不做，不报错。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        store.selectRole(developer.id)
        store.saveCard(RelayCard(source: developer.id, target: business.id, title: "核对", brief: "核对一下"))
        store.saveCard(RelayCard(source: developer.id, target: tester.id, title: "复查", brief: "复查一下"))
        for card in store.project?.cards ?? [] { store.confirmCard(card.id) }
        try await waitForTurns(store)
        try check((store.project?.role(business.id)?.unreadCount ?? 0) > 0)
        try check((store.project?.role(tester.id)?.unreadCount ?? 0) > 0)
        store.markRead(business.id)
        try check(store.project?.role(business.id)?.unreadCount == 0)
        try check((store.project?.role(tester.id)?.unreadCount ?? 0) > 0)
        store.markRead(UUID())
        try check((store.project?.role(tester.id)?.unreadCount ?? 0) > 0)
    }

    func markUnreadMarksLastMessageUnread() async throws {
        // 单个分支标为未读：看完想留着提醒时把最后一条标回未读；
        // 已有未读时不越标越多，没有消息的分支和不存在的 id 什么都不做。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        store.selectRole(developer.id)
        store.saveCard(RelayCard(source: developer.id, target: business.id, title: "核对", brief: "核对一下"))
        for card in store.project?.cards ?? [] { store.confirmCard(card.id) }
        try await waitForTurns(store)
        store.markRead(business.id)
        try check(store.project?.role(business.id)?.unreadCount == 0)
        store.markUnread(business.id)
        try check(store.project?.role(business.id)?.unreadCount == 1)
        store.markUnread(business.id)
        try check(store.project?.role(business.id)?.unreadCount == 1)
        store.markUnread(tester.id)
        try check(store.project?.role(tester.id)?.unreadCount == 0)
        store.markUnread(UUID())
        try check(store.project?.role(business.id)?.unreadCount == 1)
    }

    func cardFilterAppliesSource() throws {
        // 交接筛选加来源分支：只看某个分支发出的卡；来源和接收可以叠加筛。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        let name = { (id: UUID) in project.role(id)?.name }
        let fromBusiness = RelayCard(source: business.id, target: developer.id, title: "派活", brief: "做")
        let fromDeveloper = RelayCard(source: developer.id, target: business.id, title: "回传", brief: "做完")
        let cards = [fromBusiness, fromDeveloper]
        try check(CardFilter.apply(cards: cards, status: .all, target: nil, source: developer.id,
                                   query: "", roleName: name).map(\.title) == ["回传"])
        try check(CardFilter.apply(cards: cards, status: .all, target: business.id, source: developer.id,
                                   query: "", roleName: name).map(\.title) == ["回传"])
        try check(CardFilter.apply(cards: cards, status: .all, target: nil, source: tester.id,
                                   query: "", roleName: name).isEmpty)
    }

    func globalSearchFindsAcrossRoles() throws {
        // 全局搜索：在整个项目里找，记得一句话、不记得在哪个分支时不用一个个点开翻；
        // 按分支顺序、分支内按消息顺序返回；已归档的分支不搜；空查询不返回。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        addMessage("登录表单要加验证码", to: business.id, in: &project)
        addMessage("验证码接口已接好", to: developer.id, in: &project, isUser: false)
        addMessage("回归用例写好了", to: tester.id, in: &project)
        // 用户消息存的是带 “[DevRelay 角色]” 前缀的完整口令，只搜真正请求里的词，
        // 前缀里的角色名不该误命中。
        addMessage("[DevRelay 角色]\n开发\n[本轮请求]\n真正请求是登录", to: developer.id, in: &project)
        var hits = GlobalSearch.search(in: project, query: "验证码")
        try check(hits.map(\.roleID) == [business.id, developer.id])
        try check(hits.map(\.roleName) == [business.name, developer.name])
        try check(GlobalSearch.search(in: project, query: "真正请求").count == 1)
        try check(GlobalSearch.search(in: project, query: "开发").isEmpty)
        try check(GlobalSearch.search(in: project, query: "").isEmpty)
        try check(GlobalSearch.search(in: project, query: "不存在的词").isEmpty)
        var archivedDeveloper = try require(project.role(developer.id))
        archivedDeveloper.archived = true
        project.roles.replaceByID(archivedDeveloper)
        hits = GlobalSearch.search(in: project, query: "验证码")
        try check(hits.map(\.roleID) == [business.id])
    }

    func globalSearchSnippetTrimsAroundMatch() throws {
        // 摘要：命中处前后各留一点上下文，太长截断、首尾补省略号；短消息原样返回。
        let long = String(repeating: "垫字", count: 100) + "目标词" + String(repeating: "垫字", count: 100)
        let message = RelayMessage(isUser: false, text: long)
        let snippet = GlobalSearch.snippet(for: message, query: "目标词")
        try check(snippet.contains("目标词"))
        try check(snippet.hasPrefix("…"))
        try check(snippet.hasSuffix("…"))
        try check(!snippet.contains("\n"))
        let short = RelayMessage(isUser: true, text: "目标词很短")
        try check(GlobalSearch.snippet(for: short, query: "目标词") == "目标词很短")
        let noMatch = RelayMessage(isUser: true, text: "完全不相关的一句话")
        try check(GlobalSearch.snippet(for: noMatch, query: "目标词") == "完全不相关的一句话")
    }

    func globalSearchHighlightsQueryMatches() throws {
        // 命中词分段：命中处加粗、其余原样；多次命中都分出来；不分大小写；
        // 空查询或没有命中时整段都是未命中，界面上不加粗。
        let segments = GlobalSearch.highlightedSegments("你好世界你好", query: "你好")
        try check(segments.count == 3)
        try check(segments[0] == ("你好", true))
        try check(segments[1] == ("世界", false))
        try check(segments[2] == ("你好", true))
        let cased = GlobalSearch.highlightedSegments("Hello hello", query: "HELLO")
        try check(cased.count == 3)
        try check(cased[0] == ("Hello", true))
        try check(cased[2] == ("hello", true))
        let unicode = "İstanbul 下一个 CARD"
        let unicodeSegments = GlobalSearch.highlightedSegments(unicode, query: "card")
        try check(unicodeSegments.count == 2)
        try check(unicodeSegments.first?.text == "İstanbul 下一个 ")
        try check(unicodeSegments.last?.text == "CARD" && unicodeSegments.last?.matched == true)
        let unicodeMessage = RelayMessage(isUser: false, text: unicode)
        try check(GlobalSearch.snippet(for: unicodeMessage, query: "card", radius: 0) == "…CARD")
        let unmatched = GlobalSearch.highlightedSegments("完全不相关", query: "目标词")
        try check(unmatched.count == 1)
        try check(unmatched[0] == ("完全不相关", false))
        let emptyQuery = GlobalSearch.highlightedSegments("有内容", query: "")
        try check(emptyQuery.count == 1)
        try check(emptyQuery[0] == ("有内容", false))
        let emptyText = GlobalSearch.highlightedSegments("", query: "目标词")
        try check(emptyText.count == 1)
        try check(emptyText[0] == ("", false))
    }

    func conversationPDFStartsWithHeader() throws {
        // 对话导出 PDF：生成的数据以 %PDF 开头，标题和正文都在里面；
        // 标题和正文都空时不生成空文件。
        let data = try require(ConversationPDF.data(markdown: "# 标题\n\n正文内容", title: "示例 — 开发"))
        try check(data.starts(with: Data("%PDF".utf8)))
        try check(data.count > 100)
        try check(ConversationPDF.data(markdown: "", title: "") == nil)
        try check(ConversationPDF.data(markdown: "   \n  ", title: "   ") == nil)
    }

    func conversationPDFPaginatesLongText() throws {
        // 长对话分页：几百行正文生成的数据比一页的明显大，不会只出一页就截断。
        let short = try require(ConversationPDF.data(markdown: "只有一行", title: "短"))
        let longText = (0..<300).map { "第 \($0) 行对话内容，写长一点凑版面。" }.joined(separator: "\n")
        let long = try require(ConversationPDF.data(markdown: longText, title: "长对话"))
        try check(long.starts(with: Data("%PDF".utf8)))
        try check(long.count > short.count * 3)
    }

    func cardLinksFindsOriginalAndResult() throws {
        // 关联卡片：回传卡能找到原任务卡，任务卡能找到回传卡；没关联的两边都是空。
        let task = RelayCard(source: UUID(), target: UUID(), title: "落地登录", brief: "做")
        let result = RelayCard(source: task.target, target: task.source, title: "回传 · 落地登录",
                               brief: "做完了", kind: .result, original: task.id)
        let unrelated = RelayCard(source: UUID(), target: UUID(), title: "别家的卡", brief: "别家")
        let cards = [task, result, unrelated]
        let fromResult = CardLinks.related(for: result, in: cards)
        try check(fromResult.original?.id == task.id)
        try check(fromResult.result == nil)
        let fromTask = CardLinks.related(for: task, in: cards)
        try check(fromTask.original == nil)
        try check(fromTask.result?.id == result.id)
        let fromUnrelated = CardLinks.related(for: unrelated, in: cards)
        try check(fromUnrelated.original == nil && fromUnrelated.result == nil)
    }

    func modelCycleNextWrapsAround() throws {
        // 模型快速切换：按列表顺序切到下一个，到了末尾绕回第一个；
        // 当前不在列表里时从第一个开始；没有可用模型时不动。
        let choices = ["a", "b", "c"].map { ModelChoice(selection: ModelSelection(model: $0), title: $0) }
        try check(ModelCycle.next(choices: choices, current: ModelSelection(model: "a"))?.title == "b")
        try check(ModelCycle.next(choices: choices, current: ModelSelection(model: "c"))?.title == "a")
        try check(ModelCycle.next(choices: choices, current: ModelSelection(model: "不在列表"))?.title == "a")
        try check(ModelCycle.next(choices: [], current: ModelSelection()) == nil)
        try check(ModelCycle.next(choices: Array(choices.prefix(1)), current: ModelSelection(model: "a"))?.title == "a")
    }

    func modelMenuChoicesListCurrentProviderModels() throws {
        // 模型菜单直接选模型：菜单列的是当前提供方的可用模型，当前用的那一项
        // 能对上 ModelSelection，点它就走 switchModel；没登记模型时只剩默认项。
        let catalog = ModelCatalog(nativeModels: ["codex": ["gpt-5", "gpt-5-mini"]])
        try check(catalog.choices(for: .codex).map(\.selection) == [
            ModelSelection(), ModelSelection(model: "gpt-5"), ModelSelection(model: "gpt-5-mini"),
        ])
        try check(ModelCatalog().choices(for: .codex).map(\.selection) == [ModelSelection()])
    }

    func modelMenuChoicesForCompatibleListsConnections() throws {
        // 自配模型按接入列出：每个接入的已启用模型都是一项，标题里带接入名。
        let connection = ModelConnection(
            name: "测试网关", endpoint: "http://127.0.0.1:8081/v1",
            discoveredModels: ["model-a", "model-b"], enabledModels: ["model-a"])
        let catalog = ModelCatalog(connections: [connection])
        let choices = catalog.choices(for: .compatible)
        try check(choices.count == 1)
        try check(choices.first?.title == "model-a · 测试网关")
        try check(choices.first?.selection == ModelSelection(connectionID: connection.id, model: "model-a"))
    }

    func cycleModelMovesToNextModel() throws {
        // ⌘⌥M 在店里循环切模型：model-a → model-b → 绕回 model-a。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "收到。") }
        let connection = ModelConnection(
            name: "测试网关", endpoint: "http://127.0.0.1:8081/v1",
            discoveredModels: ["model-a", "model-b"], enabledModels: ["model-a", "model-b"]
        )
        try store.saveConnection(connection, key: "")
        store.addProject(name: "样本项目", directory: directory.path)
        var business = try require(store.role)
        business.provider = .compatible
        business.modelConnectionID = connection.id
        business.model = "model-a"
        try check(store.saveRole(business))
        store.cycleModel()
        try check(store.role?.model == "model-b")
        store.cycleModel()
        try check(store.role?.model == "model-a")
    }

    func modelMenuSwitchModelUpdatesRole() throws {
        // 菜单点选模型走 switchModel：换到已登记的第二个模型，分支的模型和
        // 选择一起变；再点当前正在用的那一项，什么都不变。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "收到。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let role = try require(store.role)
        try store.saveNativeModels(["gpt-5", "gpt-5-mini"], for: .codex)
        store.switchModel(ModelSelection(model: "gpt-5-mini"), for: role.id)
        try check(store.role?.model == "gpt-5-mini")
        try check(store.role?.modelSelection == ModelSelection(model: "gpt-5-mini"))
        store.switchModel(ModelSelection(model: "gpt-5-mini"), for: role.id)
        try check(store.role?.model == "gpt-5-mini")
    }

    func turnStatsRecordsAverageAndLongest() throws {
        // 轮次耗时统计：几轮、平均多久、最长多久；负数按 0 算；没跑过不显示。
        var stats = TurnStats()
        try check(stats.summary == nil)
        stats.record(10)
        stats.record(30)
        stats.record(-5)
        try check(stats.count == 3)
        try check(stats.total == 40)
        try check(stats.average == 40.0 / 3.0)
        try check(stats.longest == 30)
        let summary = try require(stats.summary)
        try check(summary.contains("3 轮"))
        try check(summary.contains("平均 13 秒"))
        try check(summary.contains("最长 30 秒"))
    }

    func turnStatsAreRecordedAfterSuccessfulTurn() async throws {
        // 耗时统计只记成功跑完的轮次：跑完一轮 count 是 1，和上一轮用时一起记；
        // 统计存在分支记录里，重启后还在，不是只记内存。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已完成。") }
        store.addProject(name: "示例", directory: directory.path)
        let roleID = try require(store.role?.id)
        try check(store.project?.role(roleID)?.turnStats == nil)
        try check(store.send("做完发我"))
        try await waitForTurns(store)
        try check(store.project?.role(roleID)?.turnStats?.count == 1)
        try check(store.project?.role(roleID)?.turnStats?.summary?.contains("1 轮") == true)
        let reopened = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已完成。") }
        try check(reopened.project?.role(roleID)?.turnStats?.count == 1)
    }

    func clearTurnHistoryClearsStatsAndRecords() async throws {
        // 清空轮次记录：耗时统计、最近轮次一起清掉，重启后还是空的；
        // 之后跑的新轮次照常记。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已完成。") }
        store.addProject(name: "示例", directory: directory.path)
        let roleID = try require(store.role?.id)
        try check(store.send("做完发我"))
        try await waitForTurns(store)
        try check(store.project?.role(roleID)?.turnStats?.count == 1)
        try check(store.project?.role(roleID)?.recentTurns.count == 1)
        store.clearTurnHistory(for: roleID)
        try check(store.project?.role(roleID)?.turnStats == nil)
        try check(store.project?.role(roleID)?.recentTurns.isEmpty == true)
        let reopened = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已完成。") }
        try check(reopened.project?.role(roleID)?.turnStats == nil)
        try check(reopened.project?.role(roleID)?.recentTurns.isEmpty == true)
    }

    func selectedRoleRestoresAfterRestart() throws {
        // 重启后回到上次看的分支：点开开发再重启，直接回到开发，不是从主业务重新点；
        // 切项目再切回来也一样；上次看的分支被删了，重启后回主业务。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "示例", directory: directory.path)
        let projectID = try require(store.project?.id)
        store.addRole(kind: .developer, name: "开发")
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        try check(store.selectedRoleID == developer.id)
        store.selectProject(projectID)
        try check(store.selectedRoleID == developer.id)
        let reopened = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        try check(reopened.selectedRoleID == developer.id)
        try check(reopened.deleteRole(developer.id))
        let reopenedAgain = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        try check(reopenedAgain.selectedRoleID == reopenedAgain.project?.business?.id)
    }

    func globalSearchFindsCards() throws {
        // 全局搜索搜交接卡：标题、口令、验收条件都搜；接收分支已归档的卡不搜；
        // 空查询和搜不到的词返回空。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [RelayCard(source: business.id, target: developer.id,
                                   title: "实现登录", brief: "按 PRD 做登录表单", acceptance: "能登录")]
        try check(GlobalSearch.searchCards(in: project, query: "登录").count == 1)
        try check(GlobalSearch.searchCards(in: project, query: "PRD").count == 1)
        try check(GlobalSearch.searchCards(in: project, query: "能登录").count == 1)
        try check(GlobalSearch.searchCards(in: project, query: "不存在").isEmpty)
        try check(GlobalSearch.searchCards(in: project, query: "").isEmpty)
        var archivedDeveloper = developer
        archivedDeveloper.archived = true
        project.roles.replaceByID(archivedDeveloper)
        try check(GlobalSearch.searchCards(in: project, query: "登录").isEmpty)
    }

    func globalSearchFindsCardsByNote() throws {
        // 全局搜索搜卡片备注：备注是用户自己写的“为什么先不确认、要等谁”，
        // 只记得备注里写了什么时也要能找到这张卡；标题、口令、验收照常搜。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [RelayCard(source: business.id, target: developer.id,
                                   title: "实现登录", brief: "按 PRD 做登录表单", acceptance: "能登录",
                                   note: "等老父亲确认后再发")]
        try check(GlobalSearch.searchCards(in: project, query: "老父亲").count == 1)
        try check(GlobalSearch.searchCards(in: project, query: "等老父亲确认").first?.card.title == "实现登录")
        try check(GlobalSearch.searchCards(in: project, query: "登录").count == 1)
        try check(GlobalSearch.searchCards(in: project, query: "不存在").isEmpty)
    }

    func globalSearchFindsRolesByNote() throws {
        // 全局搜索搜分支：只记得分支是干嘛的、不记得叫什么时，按备注或
        // 模型也能找到；侧边栏搜索只筛当前项目，全局搜索跨项目找。
        var project = RelayProject(name: "示例", directory: "/tmp")
        var developer = try require(project.roles.first { $0.kind == .developer })
        developer.note = "只写登录接口，不碰页面"
        developer.model = "gpt-5"
        project.roles.replaceByID(developer)
        try check(GlobalSearch.searchRoles(in: project, query: "登录接口").count == 1)
        try check(GlobalSearch.searchRoles(in: project, query: "登录接口").first?.roleName == "开发")
        try check(GlobalSearch.searchRoles(in: project, query: "gpt-5").count == 1)
        try check(GlobalSearch.searchRoles(in: project, query: "主业务").count == 1)
        try check(GlobalSearch.searchRoles(in: project, query: "不存在").isEmpty)
        // 已归档的分支不搜。
        var archivedDeveloper = try require(project.role(developer.id))
        archivedDeveloper.archived = true
        project.roles.replaceByID(archivedDeveloper)
        try check(GlobalSearch.searchRoles(in: project, query: "登录接口").isEmpty)
    }

    func globalSearchFindsRolesByProjectName() throws {
        // 全局搜索按项目名搜分支：只记得是哪个项目、忘了分支叫什么时，
        // 敲项目名把那个项目的分支都列出来挑；别的项目不混进来，
        // 已归档的分支照样不搜。
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        let projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        let hits = GlobalSearch.searchRoles(in: [projectA, projectB], query: "甲项目")
        try check(hits.map(\.roleName) == ["主业务", "开发", "测试"])
        try check(hits.allSatisfy { $0.projectName == "甲项目" })
        try check(GlobalSearch.searchRoles(in: [projectA, projectB], query: "丙项目").isEmpty)
        var archivedTester = try require(projectA.roles.first { $0.kind == .tester })
        archivedTester.archived = true
        projectA.roles.replaceByID(archivedTester)
        try check(GlobalSearch.searchRoles(in: projectA, query: "甲项目").map(\.roleName)
                  == ["主业务", "开发"])
    }

    func globalSearchFindsRolesByProjectNote() throws {
        // 全局搜索按项目备注搜分支：只记得项目是干嘛的、忘了叫什么时，
        // 敲备注里的词把那个项目的分支都列出来挑；别的项目不混进来，
        // 已归档的分支照样不搜，和按项目名搜同一条线。
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        projectA.note = "大众三期数据管理"
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        projectB.note = "埃泰克需求模块"
        let hits = GlobalSearch.searchRoles(in: [projectA, projectB], query: "数据管理")
        try check(hits.map(\.roleName) == ["主业务", "开发", "测试"])
        try check(hits.allSatisfy { $0.projectName == "甲项目" })
        let hitsB = GlobalSearch.searchRoles(in: [projectA, projectB], query: "需求模块")
        try check(hitsB.count == 3)
        try check(hitsB.allSatisfy { $0.projectName == "乙项目" })
        try check(GlobalSearch.searchRoles(in: [projectA, projectB], query: "不存在的备注").isEmpty)
        var archivedTester = try require(projectA.roles.first { $0.kind == .tester })
        archivedTester.archived = true
        projectA.roles.replaceByID(archivedTester)
        try check(GlobalSearch.searchRoles(in: projectA, query: "数据管理").map(\.roleName)
                  == ["主业务", "开发"])
    }

    func globalSearchRoleHitShowsPendingCount() throws {
        // 全局搜索分支结果行显示待确认数：搜到分支、准备跳过去之前就知道
        // 有没有卡等着审；只数发给该分支、等审核的待确认卡，已发送的不算。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "一", brief: "一"),
            RelayCard(source: business.id, target: developer.id, title: "二", brief: "二"),
            RelayCard(source: business.id, target: developer.id, title: "三", brief: "三", status: .sent),
            RelayCard(source: business.id, target: tester.id, title: "四", brief: "四"),
        ]
        try check(GlobalSearch.searchRoles(in: project, query: "开发").first?.pending == 2)
        try check(GlobalSearch.searchRoles(in: project, query: "测试").first?.pending == 1)
        try check(GlobalSearch.searchRoles(in: project, query: "主业务").first?.pending == 0)
    }

    func globalSearchRoleHitShowsRunning() throws {
        // 全局搜索分支结果行显示执行中：跳过去之前就知道这个分支正在跑，
        // 不用切过去才发现要等；和 ⌘K 行、@ 提及建议行同一条线。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let developer = try require(project.roles.first { $0.kind == .developer })
        let hits = GlobalSearch.searchRoles(in: project, query: "开发", runningIDs: [developer.id])
        try check(hits.first?.running == true)
        let others = GlobalSearch.searchRoles(in: project, query: "测试", runningIDs: [developer.id])
        try check(others.first?.running == false)
        // 不传 runningIDs 时默认都不在跑，旧的构造点不用改。
        try check(GlobalSearch.searchRoles(in: project, query: "开发").first?.running == false)
    }

    func globalSearchRoleHitShowsUnreadCount() throws {
        // 全局搜索分支结果行显示未读数：跳过去之前就知道这个分支有
        // 新消息没看，和 ⌘K 行同一条线；新分支已读数初始是 0，
        // 刚加的消息都算未读，没消息的分支是 0、不显示。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessage("一", to: developer.id, in: &project)
        addMessage("二", to: developer.id, in: &project)
        try check(GlobalSearch.searchRoles(in: project, query: "开发").first?.unread == 2)
        try check(GlobalSearch.searchRoles(in: project, query: "测试").first?.unread == 0)
    }

    func globalSearchRoleHitShowsDraft() throws {
        // 全局搜索分支结果行显示草稿标记：切走的分支里还留着半句话，
        // 搜到时先标出来，和侧边栏分支行、⌘K 行同一条线；没传草稿
        // 集合时默认不标，跨项目重载同样带上。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let developer = try require(project.roles.first { $0.kind == .developer })
        try check(GlobalSearch.searchRoles(in: project, query: "开发",
                                           draftIDs: [developer.id]).first?.draft == true)
        try check(GlobalSearch.searchRoles(in: project, query: "开发").first?.draft == false)
        try check(GlobalSearch.searchRoles(in: [project], query: "开发",
                                           draftIDs: [developer.id]).first?.draft == true)
        try check(GlobalSearch.searchRoles(in: project, query: "测试",
                                           draftIDs: [developer.id]).first?.draft == false)
    }

    func globalSearchPreferencesRoundTripAndFallback() throws {
        // 全局搜索筛选偏好：排序、类型、时间范围和两个开关存进
        // UserDefaults，下次打开接着上次的口径；存的值读不懂时回退
        // 到默认，某一段坏了只回退那一段，不把面板筛成一片空。
        let custom = GlobalSearchPreferences(
            sort: .newestFirst, kind: .cards, timeRange: .last7Days,
            options: GlobalSearch.Options(caseSensitive: true, wholeWord: true),
            currentProjectOnly: true)
        try check(GlobalSearchPreferences.decode(custom.encoded) == custom)
        // 旧版本存的五段（还没有只搜当前项目）照读，范围回退到搜全部。
        let legacy = GlobalSearchPreferences.decode("newestFirst|cards|last7Days|1|1")
        try check(legacy.sort == .newestFirst)
        try check(legacy.currentProjectOnly == false)
        try check(GlobalSearchPreferences.decode(nil) == GlobalSearchPreferences())
        try check(GlobalSearchPreferences.decode("乱写的") == GlobalSearchPreferences())
        try check(GlobalSearchPreferences.decode("newestFirst|cards") == GlobalSearchPreferences())
        let partial = GlobalSearchPreferences.decode("newestFirst|不认识|last7Days|1|0")
        try check(partial.sort == .newestFirst)
        try check(partial.kind == .all)
        try check(partial.timeRange == .last7Days)
        try check(partial.options.caseSensitive == true)
        try check(partial.options.wholeWord == false)
        let previous = UserDefaults.standard.object(forKey: GlobalSearchPreferences.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: GlobalSearchPreferences.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: GlobalSearchPreferences.defaultsKey)
            }
        }
        custom.save()
        try check(GlobalSearchPreferences.load() == custom)
        UserDefaults.standard.removeObject(forKey: GlobalSearchPreferences.defaultsKey)
        try check(GlobalSearchPreferences.load() == GlobalSearchPreferences())
    }

    func handoffPanePreferencesRoundTripAndFallback() throws {
        // 交接面板筛选偏好：状态、分组、排序存进 UserDefaults，重启后
        // 接着上次的口径；存的值读不懂时回退到默认，某一段坏了只
        // 回退那一段，不把面板筛成一片空。
        let custom = HandoffPanePreferences(status: .pending, grouping: .target,
                                            sortOrder: .newestFirst, range: .last7Days)
        try check(HandoffPanePreferences.decode(custom.encoded) == custom)
        try check(HandoffPanePreferences.decode(nil) == HandoffPanePreferences())
        try check(HandoffPanePreferences.decode("乱写的") == HandoffPanePreferences())
        try check(HandoffPanePreferences.decode("pending|target") == HandoffPanePreferences())
        // 旧版本存的三段值照读，时间范围回全部时间。
        let legacy = HandoffPanePreferences.decode("pending|target|newestFirst")
        try check(legacy.status == .pending)
        try check(legacy.grouping == .target)
        try check(legacy.sortOrder == .newestFirst)
        try check(legacy.range == .all)
        let partial = HandoffPanePreferences.decode("pending|不认识|newestFirst|不认识")
        try check(partial.status == .pending)
        try check(partial.grouping == .none)
        try check(partial.sortOrder == .newestFirst)
        try check(partial.range == .all)
        let previous = UserDefaults.standard.object(forKey: HandoffPanePreferences.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: HandoffPanePreferences.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: HandoffPanePreferences.defaultsKey)
            }
        }
        custom.save()
        try check(HandoffPanePreferences.load() == custom)
        UserDefaults.standard.removeObject(forKey: HandoffPanePreferences.defaultsKey)
        try check(HandoffPanePreferences.load() == HandoffPanePreferences())
    }

    func attachmentListPreferencesRoundTripAndFallback() throws {
        // 附件一览筛选偏好：类型、发送者、排序存进 UserDefaults，下次
        // 打开接着上次的口径；存的值读不懂时回退到默认，某一段坏了只
        // 回退那一段，不把一览筛成一片空。
        let custom = AttachmentListPreferences(kind: .images, sender: .mine, sort: .size)
        try check(AttachmentListPreferences.decode(custom.encoded) == custom)
        try check(AttachmentListPreferences.decode(nil) == AttachmentListPreferences())
        try check(AttachmentListPreferences.decode("乱写的") == AttachmentListPreferences())
        try check(AttachmentListPreferences.decode("images|mine") == AttachmentListPreferences())
        let partial = AttachmentListPreferences.decode("images|不认识|name")
        try check(partial.kind == .images)
        try check(partial.sender == .all)
        try check(partial.sort == .name)
        let previous = UserDefaults.standard.object(forKey: AttachmentListPreferences.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: AttachmentListPreferences.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: AttachmentListPreferences.defaultsKey)
            }
        }
        custom.save()
        try check(AttachmentListPreferences.load() == custom)
        UserDefaults.standard.removeObject(forKey: AttachmentListPreferences.defaultsKey)
        try check(AttachmentListPreferences.load() == AttachmentListPreferences())
    }

    func branchAttachmentsFilterByTimeRange() throws {
        // 附件一览按时间范围筛：今天 / 最近 7 天 / 最近 30 天只留
        // 范围内发的，口径和全局搜索一致；全部时间原样全留（含
        // 没时间的旧数据），限了范围没时间的筛掉，证明不了它在
        // 范围内。时间范围进偏好第四段，旧三段值照读、范围回
        // 全部时间，第四段坏了只回退范围那一段。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let day: TimeInterval = 24 * 3600
        func entry(_ name: String, _ created: Date?) -> BranchAttachmentEntry {
            BranchAttachmentEntry(attachment: RelayAttachment(name: name, isImage: true),
                                  messageIndex: 0, snippet: "摘要",
                                  isUserMessage: false, messageCreated: created)
        }
        let entries = [
            entry("今天.png", now),
            entry("三天前.png", now.addingTimeInterval(-3 * day)),
            entry("十天前.png", now.addingTimeInterval(-10 * day)),
            entry("四十天前.png", now.addingTimeInterval(-40 * day)),
            entry("没时间.png", nil),
        ]
        func names(_ range: GlobalSearch.TimeRange) -> [String] {
            BranchAttachments.filter(entries: entries, range: range, now: now)
                .map(\.attachment.name)
        }
        try check(names(.all).count == 5)
        try check(names(.today) == ["今天.png"])
        try check(names(.last7Days) == ["今天.png", "三天前.png"])
        try check(names(.last30Days) == ["今天.png", "三天前.png", "十天前.png"])
        let custom = AttachmentListPreferences(kind: .images, sender: .mine,
                                               sort: .size, range: .last7Days)
        try check(AttachmentListPreferences.decode(custom.encoded) == custom)
        let old = AttachmentListPreferences.decode("images|mine|size")
        try check(old.kind == .images && old.sender == .mine && old.sort == .size)
        try check(old.range == .all)
        let partial = AttachmentListPreferences.decode("images|mine|size|不认识")
        try check(partial.kind == .images && partial.range == .all)
        try check(AttachmentListPreferences.decode("images|mine|size|today|多一段")
                  == AttachmentListPreferences())
    }

    func branchAttachmentsHasActiveFilterDetectsNonDefaults() throws {
        // 附件一览一键清除筛选：全是默认时不给入口，任一处
        // 动过默认就算有筛选；文件名搜索不算在这里，它有自
        // 己的清空按钮，清除筛选也不动它。
        try check(BranchAttachments.hasActiveFilter() == false)
        try check(BranchAttachments.hasActiveFilter(kind: .images))
        try check(BranchAttachments.hasActiveFilter(sender: .ai))
        try check(BranchAttachments.hasActiveFilter(sort: .size))
        try check(BranchAttachments.hasActiveFilter(range: .last7Days))
    }

    func globalSearchNavigationFlattensSectionsInPanelOrder() throws {
        // 全局搜索键盘导航：四类结果按面板顺序拼成一列，分支、卡片、
        // 消息、附件；上下键越过头尾循环，和对话内搜索同一条线。
        let projectID = UUID()
        let roleID = UUID()
        let message = RelayMessage(isUser: false, text: "登录接口已调通")
        let role = GlobalSearch.RoleHit(roleID: roleID, roleName: "开发", model: "gpt-5",
                                        note: "只写登录接口", projectID: projectID, projectName: "示例")
        let card = GlobalSearch.CardHit(
            card: RelayCard(source: UUID(), target: roleID, title: "实现登录", brief: "按 PRD 做登录表单"),
            targetID: roleID, targetName: "开发", sourceName: "主业务",
            projectID: projectID, projectName: "示例")
        let hit = GlobalSearch.Hit(roleID: roleID, roleName: "开发", projectID: projectID,
                                   projectName: "示例", message: message)
        let attachment = GlobalSearch.AttachmentHit(
            attachment: RelayAttachment(name: "登录.png", isImage: true), messageID: message.id,
            messageCreated: message.created, isUser: false, roleID: roleID, roleName: "开发",
            projectID: projectID, projectName: "示例", snippet: "登录接口已调通")
        let items = GlobalSearch.flattened(roles: [role], cards: [card], messages: [hit], attachments: [attachment])
        try check(items.count == 4)
        try check(items[0].id == "role-\(roleID.uuidString)")
        try check(items[1].id == "card-\(card.card.id.uuidString)")
        try check(items[2].id == "message-\(message.id.uuidString)")
        try check(items[3].id == "attachment-\(attachment.attachment.id.uuidString)")
        // 越过头尾循环：最后一个的下一个回到开头，第一个的上一个回到末尾。
        try check(ConversationSearch.nextIndex(current: 3, count: 4) == 0)
        try check(ConversationSearch.previousIndex(current: 0, count: 4) == 3)
        try check(ConversationSearch.nextIndex(current: 0, count: 0) == 0)
        // 空列表拼出来也是空的，面板没结果时键盘不拦截。
        try check(GlobalSearch.flattened(roles: [], cards: [], messages: [], attachments: []).isEmpty)
    }

    func globalSearchKindFiltersSections() throws {
        // 全局搜索按类型筛选：选了某一类时只留对应分区，其余为空；
        // 全部时原样返回；计数行与键盘导航走同一份分区，自动跟着走。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let message = RelayMessage(isUser: true, text: "登录怎么做")
        let role = GlobalSearch.RoleHit(roleID: business.id, roleName: business.name, model: "gpt-5",
                                        note: "", projectID: project.id, projectName: project.name,
                                        pending: 0, running: false)
        let card = GlobalSearch.CardHit(
            card: RelayCard(source: business.id, target: business.id, title: "落地登录", brief: "实现登录"),
            targetID: business.id, targetName: business.name, sourceName: business.name,
            projectID: project.id, projectName: project.name)
        let hit = GlobalSearch.Hit(roleID: business.id, roleName: business.name, projectID: project.id,
                                   projectName: project.name, message: message)
        let attachment = GlobalSearch.AttachmentHit(
            attachment: RelayAttachment(name: "登录页.png", isImage: true), messageID: message.id,
            messageCreated: message.created, isUser: true, roleID: business.id, roleName: business.name,
            projectID: project.id, projectName: project.name, snippet: "登录怎么做")
        let roles = [role], cards = [card], messages = [hit], attachments = [attachment]
        let all = GlobalSearch.sections(roles: roles, cards: cards, messages: messages, attachments: attachments, kind: .all)
        try check(all.roles.count == 1 && all.cards.count == 1 && all.messages.count == 1 && all.attachments.count == 1)
        let onlyRoles = GlobalSearch.sections(roles: roles, cards: cards, messages: messages, attachments: attachments, kind: .roles)
        try check(onlyRoles.roles.count == 1 && onlyRoles.cards.isEmpty && onlyRoles.messages.isEmpty && onlyRoles.attachments.isEmpty)
        let onlyCards = GlobalSearch.sections(roles: roles, cards: cards, messages: messages, attachments: attachments, kind: .cards)
        try check(onlyCards.cards.count == 1 && onlyCards.roles.isEmpty && onlyCards.messages.isEmpty && onlyCards.attachments.isEmpty)
        let onlyMessages = GlobalSearch.sections(roles: roles, cards: cards, messages: messages, attachments: attachments, kind: .messages)
        try check(onlyMessages.messages.count == 1 && onlyMessages.roles.isEmpty && onlyMessages.cards.isEmpty && onlyMessages.attachments.isEmpty)
        let onlyAttachments = GlobalSearch.sections(roles: roles, cards: cards, messages: messages, attachments: attachments, kind: .attachments)
        try check(onlyAttachments.attachments.count == 1 && onlyAttachments.roles.isEmpty && onlyAttachments.cards.isEmpty && onlyAttachments.messages.isEmpty)
    }

    func sessionChoiceFilterMatchesTitleDirectoryAndID() throws {
        // 会话选择器搜索：按标题、目录或会话 id 筛，不区分大小写；
        // 空查询返回全部。
        let sessions = [
            SessionChoice(id: "codex-abc", title: "登录页联调", directory: "/tmp/demo"),
            SessionChoice(id: "claude-xyz", title: "退款规则核对", directory: "/tmp/shop"),
        ]
        try check(SessionChoiceFilter.filter(sessions, query: "").count == 2)
        try check(SessionChoiceFilter.filter(sessions, query: "登录页").count == 1)
        try check(SessionChoiceFilter.filter(sessions, query: "登录页").first?.id == "codex-abc")
        try check(SessionChoiceFilter.filter(sessions, query: "SHOP").count == 1)
        try check(SessionChoiceFilter.filter(sessions, query: "claude-xyz").count == 1)
        try check(SessionChoiceFilter.filter(sessions, query: "不存在").isEmpty)
    }

    func sessionChoiceSortedByRecency() throws {
        // 会话选择器按最后活动时间排序：最近动过的在上面，标题相似的
        // 会话好几个时不用先翻旧的；拿不到时间的沉底，原有顺序不变。
        let older = Date(timeIntervalSince1970: 1_700_000_000)
        let newer = Date(timeIntervalSince1970: 1_700_100_000)
        let sessions = [
            SessionChoice(id: "no-time", title: "没时间", directory: "/tmp/a"),
            SessionChoice(id: "old", title: "旧的", directory: "/tmp/b", lastActive: older),
            SessionChoice(id: "new", title: "新的", directory: "/tmp/c", lastActive: newer),
            SessionChoice(id: "no-time-2", title: "也没时间", directory: "/tmp/d"),
        ]
        try check(SessionChoiceFilter.sortedByRecency(sessions).map(\.id)
                  == ["new", "old", "no-time", "no-time-2"])
        // 和搜索一起用时先筛再排：筛出来的顺序也是最近的在前。
        try check(SessionChoiceFilter.sortedByRecency(
            SessionChoiceFilter.filter(sessions, query: "时间")).map(\.id) == ["no-time", "no-time-2"])
    }

    func sessionChoiceBoundFirstPinsCurrentBinding() throws {
        // 当前绑定的会话置顶：绑定的是旧会话时也排第一，其余保持原顺序；
        // 没绑定、绑定不在列表里、已经在第一时原样返回。
        let sessions = [
            SessionChoice(id: "new", title: "新的", directory: "/tmp/a"),
            SessionChoice(id: "bound", title: "绑着的", directory: "/tmp/b"),
            SessionChoice(id: "old", title: "旧的", directory: "/tmp/c"),
        ]
        try check(SessionChoiceFilter.boundFirst(sessions, boundID: "bound").map(\.id)
                  == ["bound", "new", "old"])
        try check(SessionChoiceFilter.boundFirst(sessions, boundID: nil).map(\.id)
                  == ["new", "bound", "old"])
        try check(SessionChoiceFilter.boundFirst(sessions, boundID: "不在").map(\.id)
                  == ["new", "bound", "old"])
        try check(SessionChoiceFilter.boundFirst(sessions, boundID: "new").map(\.id)
                  == ["new", "bound", "old"])
    }

    func sessionChoiceFilterByTimeRange() throws {
        // 会话选择器按时间范围筛：今天 / 最近 7 天 / 最近 30 天
        // 只留范围内动过的，口径和全局搜索一致；拿不到时间的
        // 会话限了范围就筛掉，全部时间原样全留；和搜索叠加。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let day: TimeInterval = 24 * 3600
        let sessions = [
            SessionChoice(id: "today", title: "登录今天的", directory: "/tmp/a",
                          lastActive: now),
            SessionChoice(id: "three-days", title: "登录三天前的", directory: "/tmp/b",
                          lastActive: now.addingTimeInterval(-3 * day)),
            SessionChoice(id: "ten-days", title: "支付十天前的", directory: "/tmp/c",
                          lastActive: now.addingTimeInterval(-10 * day)),
            SessionChoice(id: "forty-days", title: "登录四十天前的", directory: "/tmp/d",
                          lastActive: now.addingTimeInterval(-40 * day)),
            SessionChoice(id: "no-time", title: "登录没时间的", directory: "/tmp/e"),
        ]
        func ids(range: GlobalSearch.TimeRange) -> [String] {
            SessionChoiceFilter.filter(sessions, range: range, now: now).map(\.id)
        }
        try check(ids(range: .all) == ["today", "three-days", "ten-days", "forty-days", "no-time"])
        try check(ids(range: .today) == ["today"])
        try check(ids(range: .last7Days) == ["today", "three-days"])
        try check(ids(range: .last30Days) == ["today", "three-days", "ten-days"])
        // 和搜索叠加：搜“登录”再限最近 30 天，只剩今天和三天前。
        try check(SessionChoiceFilter.filter(
            SessionChoiceFilter.filter(sessions, query: "登录"),
            range: .last30Days, now: now).map(\.id) == ["today", "three-days"])
    }

    func sessionChoiceHasActiveFilterDetectsTimeRange() throws {
        // 会话选择器一键清除筛选：全部时间时不给入口，限了范围
        // 才算有筛选，和待处理总览、全局搜索同一口径。
        try check(!SessionChoiceFilter.hasActiveFilter())
        try check(!SessionChoiceFilter.hasActiveFilter(range: .all))
        try check(SessionChoiceFilter.hasActiveFilter(range: .today))
        try check(SessionChoiceFilter.hasActiveFilter(range: .last7Days))
        try check(SessionChoiceFilter.hasActiveFilter(range: .last30Days))
    }

    func composerDraftMarksUnsentText() throws {
        // 侧边栏草稿标记：没发出去的才算草稿，只有空白不算，没有也不算。
        let roleID = UUID()
        try check(!ComposerDrafts.hasDraft(for: roleID, in: [:]))
        try check(!ComposerDrafts.hasDraft(for: roleID, in: [roleID: "   "]))
        try check(ComposerDrafts.hasDraft(for: roleID, in: [roleID: "写一半的口令"]))
        // 别的分支的草稿不算到这个分支头上。
        try check(!ComposerDrafts.hasDraft(for: roleID, in: [UUID(): "写一半的口令"]))
    }

    func recentSearchesKeepMostRecentFive() throws {
        // 全局搜索最近搜索：新词放最前面，搜过的提到前面不重复，
        // 最多留 5 条；空词不记。
        try check(RecentSearches.appending("登录", to: []) == ["登录"])
        try check(RecentSearches.appending("登录", to: ["登录", "退款"]) == ["登录", "退款"])
        try check(RecentSearches.appending("退款", to: ["登录", "退款"]) == ["退款", "登录"])
        try check(RecentSearches.appending("  ", to: ["登录"]) == ["登录"])
        try check(RecentSearches.appending("六", to: ["一", "二", "三", "四", "五"]) == ["六", "一", "二", "三", "四"])
        try check(RecentSearches.maximumCount == 5)
    }

    func recentSearchesRemoveSingleTerm() throws {
        // 最近搜索单条删除：只删这一条，其余顺序不变；删不存在的词原样返回。
        try check(RecentSearches.removing("退款", from: ["登录", "退款", "验收"]) == ["登录", "验收"])
        try check(RecentSearches.removing("没有", from: ["登录"]) == ["登录"])
        try check(RecentSearches.removing("登录", from: ["登录"]) == [])
    }

    func jumpToCardSelectsTargetAndClosesSearch() throws {
        // 全局搜索跳到交接卡：先切到接收分支，记下要打开的卡，再关掉搜索面板；
        // 卡片详情由工作台在面板关掉后弹出来。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "示例", directory: directory.path)
        store.addRole(kind: .developer, name: "开发")
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "实现登录", brief: "按 PRD 做登录表单"))
        let card = try require(store.project?.cards.first)
        store.showGlobalSearch = true
        store.jumpToCard(card.id, in: developer.id)
        try check(store.selectedRoleID == developer.id)
        try check(store.pendingCardJump == card.id)
        try check(!store.showGlobalSearch)
    }

    func conversationExportIncludesAttachmentList() throws {
        // 导出对话附带附件清单：三种格式末尾都有名字、谁发的、几点发的；
        // 没有附件时不写这一节，旧导出行为不变。
        let project = RelayProject(name: "示例", directory: "/tmp")
        let role = try require(project.business)
        let day = Date(timeIntervalSince1970: 1_700_000_000)
        let messages = [
            RelayMessage(isUser: true, text: "看截图",
                         attachments: [RelayAttachment(name: "截图.png", isImage: true)], created: day),
            RelayMessage(isUser: false, text: "已看。",
                         attachments: [RelayAttachment(name: "报告.pdf", isImage: false)], created: day),
        ]
        let markdown = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: \.text)
        try check(markdown.contains("## 附件清单"))
        try check(markdown.contains("- 截图.png（用户 · "))
        try check(markdown.contains("- 报告.pdf（主业务 · "))
        let plain = ConversationExport.plainText(projectName: project.name, role: role,
                                                 messages: messages, displayText: \.text)
        try check(plain.contains("附件清单："))
        try check(plain.contains("截图.png"))
        let json = ConversationExport.json(projectName: project.name, role: role,
                                           messages: messages, displayText: \.text)
        try check(json.contains("\"attachments\""))
        try check(json.contains("报告.pdf"))
        let empty = ConversationExport.markdown(projectName: project.name, role: role,
                                                messages: [RelayMessage(isUser: true, text: "你好")],
                                                displayText: \.text)
        try check(!empty.contains("附件清单"))
    }

    func pendingOverviewGroupsPendingAcrossProjects() throws {
        // 待处理总览：只汇总待确认的卡，执行中的不算；项目按列表顺序，
        // 卡按最老优先；没有待确认的项目不成组；总数跨项目累加。
        let now = Date()
        let dev = UUID()
        var first = RelayProject(name: "甲", directory: "/tmp/a")
        first.cards = [
            RelayCard(source: UUID(), target: dev, title: "新卡", brief: "新", status: .pending,
                      created: now.addingTimeInterval(-3600)),
            RelayCard(source: UUID(), target: dev, title: "老卡", brief: "老", status: .pending,
                      created: now.addingTimeInterval(-2 * 86400)),
            RelayCard(source: UUID(), target: dev, title: "执行中", brief: "跑", status: .sending,
                      created: now.addingTimeInterval(-3 * 86400)),
        ]
        var second = RelayProject(name: "乙", directory: "/tmp/b")
        second.cards = [RelayCard(source: UUID(), target: dev, title: "乙的卡", brief: "乙",
                                  status: .pending, created: now)]
        let third = RelayProject(name: "丙", directory: "/tmp/c")
        let groups = PendingOverview.groups(projects: [first, second, third])
        try check(groups.count == 2)
        try check(groups.map(\.project.name) == ["甲", "乙"])
        try check(groups[0].cards.map(\.title) == ["老卡", "新卡"])
        try check(groups[1].cards.map(\.title) == ["乙的卡"])
        try check(PendingOverview.totalPending(in: [first, second, third]) == 3)
        try check(PendingOverview.totalPending(in: [third]) == 0)
    }

    func pendingOverviewGroupsOverdueOnly() throws {
        // 待处理总览只看超期：只留待确认里放超过一天的卡；待确认的新卡
        // 和已送达的旧卡都不进总览；默认不过滤，和以前一样。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let old = now.addingTimeInterval(-2 * 24 * 60 * 60)
        let recent = now.addingTimeInterval(-60 * 60)
        let dev = UUID()
        var project = RelayProject(name: "示例", directory: "/tmp")
        project.cards = [
            RelayCard(source: UUID(), target: dev, title: "超期的卡", brief: "放了两天", status: .pending, created: old),
            RelayCard(source: UUID(), target: dev, title: "刚发的卡", brief: "一小时前", status: .pending, created: recent),
            RelayCard(source: UUID(), target: dev, title: "已送达的旧卡", brief: "放了两天", status: .sent, created: old),
        ]
        let overdue = PendingOverview.groups(projects: [project], overdueOnly: true, now: now)
        try check(overdue.count == 1)
        try check(overdue.first?.cards.map(\.title) == ["超期的卡"])
        try check(PendingOverview.groups(projects: [project]).count == 1)
        try check(PendingOverview.groups(projects: [project]).first?.cards.count == 2)
    }

    func pendingOverviewGroupsFilterByQuery() throws {
        // 待处理总览关键字筛选：按标题、备注、接收分支名和项目名筛，
        // 不区分大小写；空关键字不过滤，和以前一样。
        var project = RelayProject(name: "甲项目", directory: "/tmp/a")
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        var noted = RelayCard(source: UUID(), target: developer.id, title: "登录页", brief: "做登录")
        noted.note = "等接口定稿"
        project.cards = [
            noted,
            RelayCard(source: UUID(), target: tester.id, title: "回归测试", brief: "跑一遍 Login 流程"),
        ]
        var other = RelayProject(name: "乙项目", directory: "/tmp/b")
        other.cards = [RelayCard(source: UUID(), target: UUID(), title: "别的卡", brief: "无关")]
        let byTitle = PendingOverview.groups(projects: [project, other], query: "登录")
        try check(byTitle.count == 1)
        try check(byTitle.first?.cards.map(\.title) == ["登录页"])
        try check(PendingOverview.groups(projects: [project, other], query: "接口定稿")
            .first?.cards.map(\.title) == ["登录页"])
        try check(PendingOverview.groups(projects: [project, other], query: "login")
            .first?.cards.map(\.title) == ["回归测试"])
        try check(PendingOverview.groups(projects: [project, other], query: tester.name)
            .first?.cards.map(\.title) == ["回归测试"])
        try check(PendingOverview.groups(projects: [project, other], query: "甲项目")
            .first?.cards.count == 2)
        try check(PendingOverview.groups(projects: [project, other], query: "  ")
            .reduce(0) { $0 + $1.cards.count } == 3)
        try check(PendingOverview.groups(projects: [project, other], query: "找不到").isEmpty)
    }

    func pendingOverviewGroupsFilterByKind() throws {
        // 待处理总览按类型筛：只看回传时派单和子需求合并都不进总览，
        // 和只看超期叠加；不传类型时和以前一样，三类都留；已送达的
        // 回传卡本来就不在总览里，筛类型也不会把它带进来。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let old = now.addingTimeInterval(-2 * 24 * 60 * 60)
        var project = RelayProject(name: "示例", directory: "/tmp")
        project.cards = [
            RelayCard(source: UUID(), target: UUID(), title: "派单卡", brief: "做登录",
                      created: old),
            RelayCard(source: UUID(), target: UUID(), title: "回传卡", brief: "已做完",
                      kind: .result, created: old),
            RelayCard(source: UUID(), target: UUID(), title: "新回传", brief: "刚回来",
                      kind: .result, created: now),
            RelayCard(source: UUID(), target: UUID(), title: "子需求卡", brief: "合并需求",
                      kind: .requirements, created: old),
            RelayCard(source: UUID(), target: UUID(), title: "已送达回传", brief: "等审核",
                      kind: .result, status: .sent, created: old),
        ]
        let results = PendingOverview.groups(projects: [project], kind: .result, now: now)
        try check(results.first?.cards.map(\.title) == ["回传卡", "新回传"])
        let overdueResults = PendingOverview.groups(projects: [project], overdueOnly: true,
                                                    kind: .result, now: now)
        try check(overdueResults.first?.cards.map(\.title) == ["回传卡"])
        try check(PendingOverview.groups(projects: [project], kind: .task, now: now)
            .first?.cards.map(\.title) == ["派单卡"])
        try check(PendingOverview.groups(projects: [project], now: now)
            .first?.cards.count == 4)
    }

    func pendingOverviewGroupsFilterByProject() throws {
        // 待处理总览按项目筛：只看一个项目时别的项目的卡不进总览，
        // 和只看超期、类型叠加；不传项目时和以前一样，全部项目都留；
        // 选了没有待确认的项目、或不存在的项目，结果为空不报错。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let old = now.addingTimeInterval(-2 * 24 * 60 * 60)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        projectA.cards = [
            RelayCard(source: UUID(), target: UUID(), title: "甲旧卡", brief: "登录",
                      created: old),
            RelayCard(source: UUID(), target: UUID(), title: "甲新卡", brief: "支付",
                      kind: .result, created: now),
        ]
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        projectB.cards = [
            RelayCard(source: UUID(), target: UUID(), title: "乙卡", brief: "回归",
                      created: old),
        ]
        let projectC = RelayProject(name: "丙项目", directory: "/tmp/c")
        let all = PendingOverview.groups(projects: [projectA, projectB, projectC], now: now)
        try check(all.map(\.project.name) == ["甲项目", "乙项目"])
        let onlyA = PendingOverview.groups(projects: [projectA, projectB, projectC],
                                           projectID: projectA.id, now: now)
        try check(onlyA.count == 1)
        try check(onlyA.first?.cards.map(\.title) == ["甲旧卡", "甲新卡"])
        let overdueA = PendingOverview.groups(projects: [projectA, projectB],
                                              overdueOnly: true, projectID: projectA.id,
                                              now: now)
        try check(overdueA.first?.cards.map(\.title) == ["甲旧卡"])
        let resultB = PendingOverview.groups(projects: [projectA, projectB],
                                             kind: .result, projectID: projectB.id, now: now)
        try check(resultB.isEmpty)
        try check(PendingOverview.groups(projects: [projectA, projectB, projectC],
                                         projectID: projectC.id, now: now).isEmpty)
        try check(PendingOverview.groups(projects: [projectA, projectB],
                                         projectID: UUID(), now: now).isEmpty)
    }

    func pendingOverviewGroupsFilterByTarget() throws {
        // 待处理总览按接收分支筛：只看发给某一支的卡，别的分支、
        // 别的项目的同名分支不混进来；和项目、类型、只看超期
        // 叠加；不传接收分支时和以前一样，选了没有待确认的分支
        // 或不存在的分支结果为空不报错。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let old = now.addingTimeInterval(-2 * 24 * 60 * 60)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        let testerA = try require(projectA.roles.first { $0.kind == .tester })
        projectA.cards = [
            RelayCard(source: businessA.id, target: developerA.id, title: "给开发旧",
                      brief: "登录", created: old),
            RelayCard(source: businessA.id, target: testerA.id, title: "给测试",
                      brief: "回归", created: old),
            RelayCard(source: businessA.id, target: developerA.id, title: "给开发回传",
                      brief: "结果", kind: .result, created: now),
        ]
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [
            RelayCard(source: businessB.id, target: developerB.id, title: "乙给开发",
                      brief: "做事", created: old),
        ]
        let projects = [projectA, projectB]
        let all = PendingOverview.groups(projects: projects, now: now)
        try check(all.map(\.cards.count) == [3, 1])
        let onlyDeveloperA = PendingOverview.groups(projects: projects,
                                                    targetID: developerA.id, now: now)
        try check(onlyDeveloperA.count == 1)
        try check(onlyDeveloperA.first?.cards.map(\.title) == ["给开发旧", "给开发回传"])
        // 和类型叠加：发给开发的里只看回传，剩一张。
        let resultToDeveloper = PendingOverview.groups(projects: projects, kind: .result,
                                                       targetID: developerA.id, now: now)
        try check(resultToDeveloper.first?.cards.map(\.title) == ["给开发回传"])
        // 和只看超期叠加：发给开发的超期卡只剩旧的那张。
        let overdueToDeveloper = PendingOverview.groups(projects: projects, overdueOnly: true,
                                                        targetID: developerA.id, now: now)
        try check(overdueToDeveloper.first?.cards.map(\.title) == ["给开发旧"])
        // 项目指别处时交集为空，选不存在的分支也为空。
        try check(PendingOverview.groups(projects: projects, projectID: projectB.id,
                                         targetID: developerA.id, now: now).isEmpty)
        try check(PendingOverview.groups(projects: projects, targetID: UUID(),
                                         now: now).isEmpty)
    }

    func pendingOverviewGroupsFilterBySource() throws {
        // 待处理总览按来源分支筛：只看某一支发回来的卡，别的
        // 分支、别的项目的同名分支不混进来；和接收分支、类型、
        // 只看超期叠加；不传来源分支时和以前一样，选了没有
        // 待确认的分支或不存在的分支结果为空不报错。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let old = now.addingTimeInterval(-2 * 24 * 60 * 60)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        let testerA = try require(projectA.roles.first { $0.kind == .tester })
        projectA.cards = [
            RelayCard(source: developerA.id, target: businessA.id, title: "开发回传旧",
                      brief: "登录", kind: .result, created: old),
            RelayCard(source: testerA.id, target: businessA.id, title: "测试回传",
                      brief: "回归", kind: .result, created: old),
            RelayCard(source: developerA.id, target: testerA.id, title: "开发派给测试",
                      brief: "复查", created: now),
        ]
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [
            RelayCard(source: developerB.id, target: businessB.id, title: "乙开发回传",
                      brief: "做事", kind: .result, created: old),
        ]
        let projects = [projectA, projectB]
        try check(PendingOverview.groups(projects: projects, now: now).map(\.cards.count)
                  == [3, 1])
        let onlyDeveloperA = PendingOverview.groups(projects: projects,
                                                    sourceID: developerA.id, now: now)
        try check(onlyDeveloperA.count == 1)
        try check(onlyDeveloperA.first?.cards.map(\.title) == ["开发回传旧", "开发派给测试"])
        // 和接收分支叠加：开发发给测试的只剩一张。
        let developerToTester = PendingOverview.groups(projects: projects,
                                                       targetID: testerA.id,
                                                       sourceID: developerA.id, now: now)
        try check(developerToTester.first?.cards.map(\.title) == ["开发派给测试"])
        // 和类型叠加：开发发出的里只看回传，剩一张。
        let resultsFromDeveloper = PendingOverview.groups(projects: projects, kind: .result,
                                                          sourceID: developerA.id, now: now)
        try check(resultsFromDeveloper.first?.cards.map(\.title) == ["开发回传旧"])
        // 和只看超期叠加：开发发出的超期卡只剩旧的那张。
        let overdueFromDeveloper = PendingOverview.groups(projects: projects, overdueOnly: true,
                                                          sourceID: developerA.id, now: now)
        try check(overdueFromDeveloper.first?.cards.map(\.title) == ["开发回传旧"])
        // 项目指别处时交集为空，选不存在的分支也为空。
        try check(PendingOverview.groups(projects: projects, projectID: projectB.id,
                                         sourceID: developerA.id, now: now).isEmpty)
        try check(PendingOverview.groups(projects: projects, sourceID: UUID(),
                                         now: now).isEmpty)
    }

    func pendingOverviewGroupsFilterByTimeRange() throws {
        // 待处理总览按时间范围筛：只看今天、最近 7 天或最近
        // 30 天建的待确认卡，范围外的项目不成组；和只看超期
        // 叠加时超期卡（放超过一天）在今天里筛空、最近 7 天
        // 里只剩三天前那张；不传范围时和以前一样。
        let dayStart = Calendar.current.startOfDay(
            for: Date(timeIntervalSince1970: 1_700_000_000))
        let now = dayStart.addingTimeInterval(12 * 3600)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        projectA.cards = [
            RelayCard(source: businessA.id, target: developerA.id, title: "今天卡",
                      brief: "登录", created: now.addingTimeInterval(-3600)),
            RelayCard(source: businessA.id, target: developerA.id, title: "三天前卡",
                      brief: "支付", created: now.addingTimeInterval(-3 * 86400)),
            RelayCard(source: businessA.id, target: developerA.id, title: "十天前卡",
                      brief: "搜索", created: now.addingTimeInterval(-10 * 86400)),
            RelayCard(source: businessA.id, target: developerA.id, title: "四十天前卡",
                      brief: "归档", created: now.addingTimeInterval(-40 * 86400)),
        ]
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [
            RelayCard(source: businessB.id, target: developerB.id, title: "乙旧卡",
                      brief: "做事", created: now.addingTimeInterval(-40 * 86400)),
        ]
        let projects = [projectA, projectB]
        try check(PendingOverview.groups(projects: projects, now: now).map(\.cards.count)
                  == [4, 1])
        let today = PendingOverview.groups(projects: projects, range: .today, now: now)
        try check(today.count == 1)
        try check(today.first?.cards.map(\.title) == ["今天卡"])
        let last7 = PendingOverview.groups(projects: projects, range: .last7Days, now: now)
        try check(last7.first?.cards.map(\.title) == ["三天前卡", "今天卡"])
        let last30 = PendingOverview.groups(projects: projects, range: .last30Days, now: now)
        try check(last30.first?.cards.map(\.title) == ["十天前卡", "三天前卡", "今天卡"])
        // 和只看超期叠加：今天里没有超期卡，最近 7 天里只剩三天前那张。
        try check(PendingOverview.groups(projects: projects, overdueOnly: true,
                                         range: .today, now: now).isEmpty)
        let overdueLast7 = PendingOverview.groups(projects: projects, overdueOnly: true,
                                                  range: .last7Days, now: now)
        try check(overdueLast7.first?.cards.map(\.title) == ["三天前卡"])
    }

    func pendingOverviewGroupsFilterNotedOnly() throws {
        // 待处理总览只看有备注：跨项目审卡前先挑留过话的几张，
        // 备注只有空白的不算、没备注的项目不成组；和只看超期、
        // 关键字叠加，关着时和以前一样。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        projectA.cards = [
            RelayCard(source: businessA.id, target: developerA.id, title: "等回传卡",
                      brief: "登录", created: now.addingTimeInterval(-2 * 86400),
                      note: "等开发回传再确认"),
            RelayCard(source: businessA.id, target: developerA.id, title: "没备注卡",
                      brief: "登录", created: now.addingTimeInterval(-3600)),
            RelayCard(source: businessA.id, target: developerA.id, title: "空白备注卡",
                      brief: "支付", created: now.addingTimeInterval(-1800),
                      note: "   "),
        ]
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [
            RelayCard(source: businessB.id, target: developerB.id, title: "乙没备注卡",
                      brief: "做事", created: now.addingTimeInterval(-3600)),
        ]
        let projects = [projectA, projectB]
        try check(PendingOverview.groups(projects: projects, now: now)
            .map(\.cards.count) == [3, 1])
        let noted = PendingOverview.groups(projects: projects, notedOnly: true, now: now)
        try check(noted.count == 1)
        try check(noted.first?.cards.map(\.title) == ["等回传卡"])
        // 和只看超期叠加：留过话的那张放了两天，超期里还在。
        let overdueNoted = PendingOverview.groups(projects: projects, overdueOnly: true,
                                                  notedOnly: true, now: now)
        try check(overdueNoted.first?.cards.map(\.title) == ["等回传卡"])
        // 和关键字叠加：搜“支付”又只看有备注，空白备注那张不算。
        try check(PendingOverview.groups(projects: projects, query: "支付",
                                         notedOnly: true, now: now).isEmpty)
    }

    func pendingOverviewGroupsFilterUncheckedAcceptanceOnly() throws {
        // 待处理总览只看验收未完成：验收还没勾完的卡跨项目先
        // 挑出来对着验收审，没写验收的不算、全勾完的不算、
        // 没未完成的项目不成组；和只看有备注、关键字叠加，
        // 关着时和以前一样。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        projectA.cards = [
            RelayCard(source: businessA.id, target: developerA.id, title: "勾了一半卡",
                      brief: "登录", acceptance: "- 能登录\n- 能退出",
                      created: now.addingTimeInterval(-2 * 86400),
                      checkedAcceptance: [0], note: "等开发回传再确认"),
            RelayCard(source: businessA.id, target: developerA.id, title: "全勾完卡",
                      brief: "登录", acceptance: "- 能登录",
                      created: now.addingTimeInterval(-3600),
                      checkedAcceptance: [0]),
            RelayCard(source: businessA.id, target: developerA.id, title: "没验收卡",
                      brief: "支付", created: now.addingTimeInterval(-1800)),
            RelayCard(source: businessA.id, target: developerA.id, title: "没勾卡",
                      brief: "支付", acceptance: "- 能支付",
                      created: now.addingTimeInterval(-900)),
        ]
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [
            RelayCard(source: businessB.id, target: developerB.id, title: "乙全勾完卡",
                      brief: "做事", acceptance: "- 做完",
                      created: now.addingTimeInterval(-3600),
                      checkedAcceptance: [0]),
        ]
        let projects = [projectA, projectB]
        try check(PendingOverview.groups(projects: projects, now: now)
            .map(\.cards.count) == [4, 1])
        let unchecked = PendingOverview.groups(
            projects: projects, uncheckedAcceptanceOnly: true, now: now)
        try check(unchecked.count == 1)
        try check(unchecked.first?.cards.map(\.title) == ["勾了一半卡", "没勾卡"])
        // 和只看有备注叠加：勾了一半那张留过话，没勾那张没备注。
        let notedUnchecked = PendingOverview.groups(
            projects: projects, notedOnly: true,
            uncheckedAcceptanceOnly: true, now: now)
        try check(notedUnchecked.first?.cards.map(\.title) == ["勾了一半卡"])
        // 和关键字叠加：搜“支付”只剩没勾的那张。
        let queried = PendingOverview.groups(
            projects: projects, query: "支付",
            uncheckedAcceptanceOnly: true, now: now)
        try check(queried.first?.cards.map(\.title) == ["没勾卡"])
    }

    func pendingOverviewGroupsFilterAttachmentsOnly() throws {
        // 待处理总览只看有附件：卡跟着截图或文件一起派的时
        // 跨项目先挑带了附件的对着原图审，附件为空数组的不
        // 算、没带附件的项目不成组；和只看有备注、关键字叠
        // 加，关着时和以前一样。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        projectA.cards = [
            RelayCard(source: businessA.id, target: developerA.id, title: "带截图卡",
                      brief: "登录", created: now.addingTimeInterval(-2 * 86400),
                      attachments: [RelayAttachment(name: "登录页.png", isImage: true)],
                      note: "对着截图改"),
            RelayCard(source: businessA.id, target: developerA.id, title: "没附件卡",
                      brief: "登录", created: now.addingTimeInterval(-3600)),
            RelayCard(source: businessA.id, target: developerA.id, title: "空附件卡",
                      brief: "支付", created: now.addingTimeInterval(-1800),
                      attachments: []),
            RelayCard(source: businessA.id, target: developerA.id, title: "带日志卡",
                      brief: "支付", created: now.addingTimeInterval(-900),
                      attachments: [RelayAttachment(name: "日志.txt", isImage: false)]),
        ]
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [
            RelayCard(source: businessB.id, target: developerB.id, title: "乙没附件卡",
                      brief: "做事", created: now.addingTimeInterval(-3600)),
        ]
        let projects = [projectA, projectB]
        try check(PendingOverview.groups(projects: projects, now: now)
            .map(\.cards.count) == [4, 1])
        let attached = PendingOverview.groups(
            projects: projects, attachmentsOnly: true, now: now)
        try check(attached.count == 1)
        try check(attached.first?.cards.map(\.title) == ["带截图卡", "带日志卡"])
        // 和只看有备注叠加：带附件又留过话的只剩带截图那张。
        let notedAttached = PendingOverview.groups(
            projects: projects, notedOnly: true,
            attachmentsOnly: true, now: now)
        try check(notedAttached.first?.cards.map(\.title) == ["带截图卡"])
        // 和关键字叠加：搜“支付”只剩带日志的那张，空附件不算。
        let queried = PendingOverview.groups(
            projects: projects, query: "支付",
            attachmentsOnly: true, now: now)
        try check(queried.first?.cards.map(\.title) == ["带日志卡"])
    }

    func pendingOverviewHasActiveFilterDetectsNonDefaults() throws {
        // 待处理总览一键清除筛选：全是默认时不给入口，任一处
        // 动过默认就算有筛选；关键字不算在这里，它有自己的
        // 清空按钮，清除筛选也不动它。
        try check(PendingOverview.hasActiveFilter() == false)
        try check(PendingOverview.hasActiveFilter(overdueOnly: true))
        try check(PendingOverview.hasActiveFilter(kind: .result))
        try check(PendingOverview.hasActiveFilter(projectID: UUID()))
        try check(PendingOverview.hasActiveFilter(sort: .newestFirst))
        try check(PendingOverview.hasActiveFilter(targetID: UUID()))
        try check(PendingOverview.hasActiveFilter(sourceID: UUID()))
        try check(PendingOverview.hasActiveFilter(range: .last7Days))
        try check(PendingOverview.hasActiveFilter(notedOnly: true))
        try check(PendingOverview.hasActiveFilter(uncheckedAcceptanceOnly: true))
        try check(PendingOverview.hasActiveFilter(attachmentsOnly: true))
    }

    func pendingOverviewFlattenedFollowsScreenOrder() throws {
        // 待处理总览键盘导航：扁平列按屏幕上的顺序排——项目、接收分支
        // 段（按分支顺序，不是卡的创建时间交错）、段内最老优先；每行
        // 带卡所在的项目，回车打开时不用再找。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        let testerA = try require(projectA.roles.first { $0.kind == .tester })
        projectA.cards = [
            RelayCard(source: businessA.id, target: testerA.id, title: "给测试旧",
                      brief: "回归", created: now),
            RelayCard(source: businessA.id, target: developerA.id, title: "给开发新",
                      brief: "支付", created: now.addingTimeInterval(2 * 3600)),
            RelayCard(source: businessA.id, target: developerA.id, title: "给开发旧",
                      brief: "登录", created: now.addingTimeInterval(3600)),
            RelayCard(source: businessA.id, target: testerA.id, title: "给测试新",
                      brief: "冒烟", created: now.addingTimeInterval(3 * 3600)),
        ]
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [
            RelayCard(source: businessB.id, target: developerB.id, title: "乙项目卡",
                      brief: "做事", created: now),
        ]
        let items = PendingOverview.flattened(
            groups: PendingOverview.groups(projects: [projectA, projectB], now: now))
        try check(items.map(\.card.title)
                  == ["给开发旧", "给开发新", "给测试旧", "给测试新", "乙项目卡"])
        try check(items.map(\.projectID)
                  == [projectA.id, projectA.id, projectA.id, projectA.id, projectB.id])
        try check(PendingOverview.flattened(groups: []).isEmpty)
    }

    func pendingOverviewMarkdownExportsShownCards() throws {
        // 待处理总览导出 Markdown：按项目、接收分支分段，带路由、放了
        // 多久（超期标出来）、备注、口令和验收清单勾选状态；筛出来的
        // 几张就导几张，没筛到的卡不混进来。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var project = RelayProject(name: "甲项目", directory: "/tmp/a")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        var old = RelayCard(source: business.id, target: developer.id, title: "登录页",
                            brief: "做登录页", acceptance: "- 能登录\n- 有报错提示",
                            status: .pending, created: now.addingTimeInterval(-2 * 86400))
        old.note = "等接口定稿"
        old.checkedAcceptance = [0]
        let fresh = RelayCard(source: business.id, target: developer.id, title: "支付页",
                              brief: "做支付页", status: .pending,
                              created: now.addingTimeInterval(-3600))
        project.cards = [fresh, old]
        let groups = PendingOverview.groups(projects: [project], now: now)
        let markdown = PendingOverview.markdown(groups: groups, now: now)
        try check(markdown.hasPrefix("# 待处理总览\n"))
        try check(markdown.contains("共 2 张待确认交接，其中 1 张已超期"))
        try check(markdown.contains("## 甲项目 · 2 张"))
        try check(markdown.contains("### 发给\(developer.name) · 2 张"))
        // 段内最老优先：登录页在支付页前面。
        let oldIndex = try require(markdown.range(of: "#### 登录页")).lowerBound
        let freshIndex = try require(markdown.range(of: "#### 支付页")).lowerBound
        try check(oldIndex < freshIndex)
        try check(markdown.contains("- 路由：\(business.name) → \(developer.name)"))
        try check(markdown.contains("- 创建：2天前（已超期）"))
        try check(markdown.contains("- 创建：1小时前\n"))
        try check(markdown.contains("- 备注：等接口定稿"))
        try check(markdown.contains("做登录页"))
        try check(markdown.contains("- [x] 能登录"))
        try check(markdown.contains("- [ ] 有报错提示"))
        // 只看超期时导出的就是筛出来的那一张。
        let overdueOnly = PendingOverview.groups(projects: [project], overdueOnly: true, now: now)
        let filtered = PendingOverview.markdown(groups: overdueOnly, now: now)
        try check(filtered.contains("共 1 张待确认交接，其中 1 张已超期"))
        try check(!filtered.contains("支付页"))
    }

    func pendingOverviewOverduePreferencePersists() throws {
        // 待处理总览只看超期开关记下来：存了超期下次打开还是超期，
        // 存了全看或没存过、存的值读不懂都回全看，不把总览筛成空。
        try check(PendingOverviewPreference.decode("overdueOnly") == true)
        try check(PendingOverviewPreference.decode("all") == false)
        try check(PendingOverviewPreference.decode(nil) == false)
        try check(PendingOverviewPreference.decode("乱写的") == false)
        let previous = UserDefaults.standard.object(forKey: PendingOverviewPreference.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: PendingOverviewPreference.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: PendingOverviewPreference.defaultsKey)
            }
        }
        PendingOverviewPreference.save(true)
        try check(PendingOverviewPreference.load() == true)
        PendingOverviewPreference.save(false)
        try check(PendingOverviewPreference.load() == false)
        UserDefaults.standard.removeObject(forKey: PendingOverviewPreference.defaultsKey)
        try check(PendingOverviewPreference.load() == false)
    }

    func pendingOverviewSortNewestFirstReversesCards() throws {
        // 待处理总览排序：默认最老优先，最新优先时段内卡倒过来，
        // 接收分支段的顺序不变，键盘导航和导出跟着走；排序偏好和
        // 只看超期存同一份，旧一段值照读、坏段只回退那一段。
        let now = Date()
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "开新", brief: "新",
                      status: .pending, created: now.addingTimeInterval(-3600)),
            RelayCard(source: business.id, target: developer.id, title: "开老", brief: "老",
                      status: .pending, created: now.addingTimeInterval(-2 * 86400)),
            RelayCard(source: business.id, target: tester.id, title: "测中", brief: "中",
                      status: .pending, created: now.addingTimeInterval(-7200)),
        ]
        let oldest = PendingOverview.groups(projects: [project])
        try check(oldest.first?.cards.map(\.title) == ["开老", "测中", "开新"])
        let newest = PendingOverview.groups(projects: [project], sort: .newestFirst)
        try check(newest.first?.cards.map(\.title) == ["开新", "测中", "开老"])
        let sections = PendingOverview.sections(for: try require(newest.first))
        try check(sections.map(\.targetName) == ["开发", "测试"])
        try check(sections[0].cards.map(\.title) == ["开新", "开老"])
        try check(PendingOverview.flattened(groups: newest).map(\.card.title)
                  == ["开新", "开老", "测中"])
        let markdown = PendingOverview.markdown(groups: newest, sort: .newestFirst, now: now)
        try check(markdown.contains("按最新优先排"))
        let newIndex = try require(markdown.range(of: "#### 开新")).lowerBound
        let oldIndex = try require(markdown.range(of: "#### 开老")).lowerBound
        try check(newIndex < oldIndex)
        try check(PendingOverviewPreference.decodeSort("overdueOnly") == .oldestFirst)
        try check(PendingOverviewPreference.decodeSort("all|newestFirst") == .newestFirst)
        try check(PendingOverviewPreference.decodeSort("all|乱写的") == .oldestFirst)
        try check(PendingOverviewPreference.decode("overdueOnly|newestFirst") == true)
        try check(PendingOverviewPreference.encode(overdueOnly: true, sort: .newestFirst)
                  == "overdueOnly|newestFirst")
    }

    func pendingOverviewSectionsGroupByTargetRole() throws {
        // 待处理总览按接收分支分段：段按项目里分支的顺序排，段内卡按最老优先；
        // 只汇总待确认的卡，执行中的不算。
        let now = Date()
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let tester = try require(project.roles.first { $0.kind == .tester })
        project.cards = [
            RelayCard(source: business.id, target: tester.id, title: "测新", brief: "新", status: .pending,
                      created: now.addingTimeInterval(-3600)),
            RelayCard(source: business.id, target: developer.id, title: "开新", brief: "新", status: .pending,
                      created: now.addingTimeInterval(-7200)),
            RelayCard(source: business.id, target: developer.id, title: "开老", brief: "老", status: .pending,
                      created: now.addingTimeInterval(-2 * 86400)),
            RelayCard(source: business.id, target: developer.id, title: "执行中", brief: "跑", status: .sending,
                      created: now.addingTimeInterval(-3 * 86400)),
        ]
        let group = try require(PendingOverview.groups(projects: [project]).first)
        let sections = PendingOverview.sections(for: group)
        try check(sections.map(\.targetName) == ["开发", "测试"])
        try check(sections[0].cards.map(\.title) == ["开老", "开新"])
        try check(sections[1].cards.map(\.title) == ["测新"])
    }

    func pendingOverviewSectionsFallbackForMissingTarget() throws {
        // 接收分支已不在项目里时段名写“接收分支”，卡不丢。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let gone = UUID()
        project.cards = [RelayCard(source: business.id, target: gone, title: "孤卡", brief: "孤", status: .pending)]
        let group = try require(PendingOverview.groups(projects: [project]).first)
        let sections = PendingOverview.sections(for: group)
        try check(sections.count == 1)
        try check(sections[0].targetName == "接收分支")
        try check(sections[0].cards.map(\.title) == ["孤卡"])
    }

    func pendingOverviewJumpSwitchesProjectAndOpensCard() throws {
        // 总览里跳到某张卡：先切到它所在的项目、再切到接收分支，记下要打开的卡，
        // 关掉总览面板；卡片详情由工作台在面板关掉后弹出来。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "甲", directory: directory.path)
        let dirB = directory.appending(path: "b")
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        store.addProject(name: "乙", directory: dirB.path)
        let projectB = try require(store.project)
        let business = try require(projectB.business)
        let developer = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "实现登录", brief: "按 PRD 做登录表单"))
        let card = try require(store.project?.cards.first)
        store.showPendingOverview = true
        store.jumpToCard(card.id, in: projectB.id, to: developer.id)
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developer.id)
        try check(store.pendingCardJump == card.id)
        try check(!store.showPendingOverview)
    }

    func confirmCancelRestoreCardAcrossProjects() async throws {
        // 待处理总览和全局搜索汇了全部项目的卡：右键确认/撤销/恢复以前
        // 只查当前项目，别的项目的卡点了没反应也不报错；现在按卡所在的
        // 项目处理，不用先切过去，当前项目也不被切走。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "已处理。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let dirB = directory.appending(path: "b")
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        store.addProject(name: "乙", directory: dirB.path)
        let projectB = try require(store.project)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙的任务", brief: "做乙的事"))
        store.saveCard(RelayCard(source: businessB.id, target: developerB.id,
                                 title: "乙的另一张", brief: "先放着"))
        let cardsB = try require(store.data.projects.first { $0.id == projectB.id }).cards
        try check(cardsB.count == 2)
        func statusB(_ id: UUID) -> CardStatus? {
            store.data.projects.first { $0.id == projectB.id }?.cards.first { $0.id == id }?.status
        }
        // 切回项目甲，再处理项目乙的卡。
        store.selectProject(projectA.id)
        store.cancelCard(cardsB[1].id, in: projectB.id)
        try check(statusB(cardsB[1].id) == .cancelled)
        store.restoreCard(cardsB[1].id, in: projectB.id)
        try check(statusB(cardsB[1].id) == .pending)
        store.confirmCard(cardsB[0].id, in: projectB.id)
        var waited = 0
        while statusB(cardsB[0].id) == .sending, waited < 200 {
            try await Task.sleep(for: .milliseconds(10))
            waited += 1
        }
        // 任务卡轮次结束置为已送达（.sent），回传卡另生成一张待确认。
        try check(statusB(cardsB[0].id) == .sent)
        try check(store.project?.id == projectA.id)
    }

    func starredOverviewGroupsAcrossProjects() throws {
        // 收藏一览：全部项目的星标消息按项目、分支分段，段内最新在上面；
        // 没收藏的分支不成段、没收藏的项目不成组，已归档分支的收藏也列。
        let now = Date()
        var projectA = RelayProject(name: "甲", directory: "/tmp/a")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        var business = businessA
        business.messages = [
            RelayMessage(isUser: false, text: "旧收藏", starred: true,
                         created: now.addingTimeInterval(-86400)),
            RelayMessage(isUser: true, text: "没收藏", created: now),
            RelayMessage(isUser: false, text: "新收藏", starred: true, created: now),
        ]
        projectA.roles.replaceByID(business)
        var developer = developerA
        developer.archived = true
        developer.messages = [RelayMessage(isUser: false, text: "归档分支的收藏", starred: true, created: now)]
        projectA.roles.replaceByID(developer)
        let projectB = RelayProject(name: "乙", directory: "/tmp/b")
        let groups = StarredOverview.groups(projects: [projectA, projectB])
        try check(groups.count == 1)
        try check(groups.first?.project.id == projectA.id)
        try check(groups.first?.count == 3)
        try check(groups.first?.sections.map(\.roleName) == ["主业务", "开发"])
        try check(groups.first?.sections.first?.entries.map(\.message.text) == ["新收藏", "旧收藏"])
        try check(groups.first?.sections.last?.archived == true)
        try check(StarredOverview.totalStarred(in: [projectA, projectB]) == 3)
        try check(StarredOverview.groups(projects: [projectB]).isEmpty)
    }

    func starredOverviewSearchFiltersByKeyword() throws {
        // 收藏一览关键字搜索：正文、分支名、项目名对得上的都留，
        // 不区分大小写；没收藏的消息不因为正文对上就混进来，
        // 空查询和不带查询同一口径。
        var project = RelayProject(name: "支付项目", directory: "/tmp/pay")
        var business = try require(project.business)
        business.messages = [
            RelayMessage(isUser: false, text: "登录接口先定下来", starred: true),
            RelayMessage(isUser: false, text: "退款规则待确认", starred: true),
            RelayMessage(isUser: true, text: "登录页也要改", created: Date()),
        ]
        project.roles.replaceByID(business)
        let byText = StarredOverview.groups(projects: [project], query: "登录")
        try check(byText.first?.count == 1)
        try check(byText.first?.sections.first?.entries.first?.message.text == "登录接口先定下来")
        // 分支名、项目名对上时整段都留。
        try check(StarredOverview.groups(projects: [project], query: "主业务").first?.count == 2)
        try check(StarredOverview.groups(projects: [project], query: "支付").first?.count == 2)
        try check(StarredOverview.groups(projects: [project], query: "不存在的词").isEmpty)
        try check(StarredOverview.groups(projects: [project], query: "  ").first?.count == 2)
        try check(StarredOverview.groups(projects: [project]).first?.count == 2)
    }

    func starredOverviewFilterBySender() throws {
        // 收藏一览按发送者筛：只看我的消息或 AI 回复，和关键字叠加；
        // 没收藏的不因为发送者对上就混进来，默认全部和以前一样。
        var project = RelayProject(name: "示例", directory: "/tmp")
        var business = try require(project.business)
        business.messages = [
            RelayMessage(isUser: true, text: "登录接口先定下来", starred: true),
            RelayMessage(isUser: false, text: "接口定稿了", starred: true),
            RelayMessage(isUser: false, text: "退款规则待确认", starred: true),
            RelayMessage(isUser: true, text: "没收藏的口径"),
        ]
        project.roles.replaceByID(business)
        let mine = StarredOverview.groups(projects: [project], sender: .mine)
        try check(mine.first?.count == 1)
        try check(mine.first?.sections.first?.entries.first?.message.text == "登录接口先定下来")
        let ai = StarredOverview.groups(projects: [project], sender: .ai)
        try check(ai.first?.count == 2)
        try check(ai.first?.sections.first?.entries.allSatisfy { !$0.message.isUser } == true)
        // 和关键字叠加：搜“接口”再只看 AI，只剩 AI 那条。
        let aiByKeyword = StarredOverview.groups(projects: [project], query: "接口", sender: .ai)
        try check(aiByKeyword.first?.count == 1)
        try check(aiByKeyword.first?.sections.first?.entries.first?.message.text == "接口定稿了")
        try check(StarredOverview.groups(projects: [project]).first?.count == 3)
        try check(StarredOverview.groups(projects: [project], sender: .all).first?.count == 3)
    }

    func starredOverviewGroupsFilterByProject() throws {
        // 收藏一览按项目筛：只看一个项目时别的项目的收藏不进一览，
        // 和发送者、关键字叠加；不传项目时和以前一样，全部项目都
        // 留；选了没有收藏的项目、或不存在的项目，结果为空不报错。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        var businessA = try require(projectA.business)
        businessA.messages = [
            RelayMessage(isUser: false, text: "甲结论", starred: true, created: now),
            RelayMessage(isUser: true, text: "甲口径", starred: true,
                         created: now.addingTimeInterval(3600)),
        ]
        projectA.roles.replaceByID(businessA)
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        var businessB = try require(projectB.business)
        businessB.messages = [
            RelayMessage(isUser: false, text: "乙结论", starred: true, created: now),
        ]
        projectB.roles.replaceByID(businessB)
        let projectC = RelayProject(name: "丙项目", directory: "/tmp/c")
        let all = StarredOverview.groups(projects: [projectA, projectB, projectC])
        try check(all.map(\.project.name) == ["甲项目", "乙项目"])
        let onlyA = StarredOverview.groups(projects: [projectA, projectB, projectC],
                                           projectID: projectA.id)
        try check(onlyA.count == 1)
        try check(onlyA.first?.sections.first?.entries.map(\.message.text)
                  == ["甲口径", "甲结论"])
        // 和发送者叠加：甲项目只看 AI 回复，只剩甲结论。
        let aiA = StarredOverview.groups(projects: [projectA, projectB],
                                         sender: .ai, projectID: projectA.id)
        try check(aiA.first?.sections.first?.entries.map(\.message.text) == ["甲结论"])
        // 和关键字叠加：搜“结论”再只看乙项目，只剩乙结论，
        // 甲结论不因为关键字对上就混进来。
        let keywordB = StarredOverview.groups(projects: [projectA, projectB],
                                              query: "结论", projectID: projectB.id)
        try check(keywordB.first?.sections.first?.entries.map(\.message.text) == ["乙结论"])
        try check(StarredOverview.groups(projects: [projectA, projectB, projectC],
                                         projectID: projectC.id).isEmpty)
        try check(StarredOverview.groups(projects: [projectA, projectB],
                                         projectID: UUID()).isEmpty)
    }

    func starredOverviewGroupsFilterByRole() throws {
        // 收藏一览按分支筛：只看一支时同项目别的分支、别的项目
        // 同名分支的收藏都不进一览，和项目、发送者、关键字叠加；
        // 不传分支时和以前一样；选了没收藏或不存在的分支为空。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        var businessA = try require(projectA.business)
        businessA.messages = [
            RelayMessage(isUser: false, text: "主业务结论", starred: true, created: now),
        ]
        projectA.roles.replaceByID(businessA)
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.messages = [
            RelayMessage(isUser: false, text: "开发结论", starred: true, created: now),
            RelayMessage(isUser: true, text: "开发口径", starred: true,
                         created: now.addingTimeInterval(3600)),
        ]
        projectA.roles.replaceByID(developerA)
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        var developerB = try require(projectB.roles.first { $0.kind == .developer })
        developerB.messages = [
            RelayMessage(isUser: false, text: "乙开发结论", starred: true, created: now),
        ]
        projectB.roles.replaceByID(developerB)
        let onlyDeveloperA = StarredOverview.groups(
            projects: [projectA, projectB], roleID: developerA.id)
        try check(onlyDeveloperA.count == 1)
        try check(onlyDeveloperA.first?.project.name == "甲项目")
        try check(onlyDeveloperA.first?.sections.map(\.roleName) == [developerA.name])
        try check(onlyDeveloperA.first?.sections.first?.entries.map(\.message.text)
                  == ["开发口径", "开发结论"])
        // 和发送者叠加：开发分支只看 AI 回复，只剩开发结论。
        let aiDeveloperA = StarredOverview.groups(
            projects: [projectA, projectB], sender: .ai, roleID: developerA.id)
        try check(aiDeveloperA.first?.sections.first?.entries.map(\.message.text) == ["开发结论"])
        // 和关键字叠加：搜“结论”再只看乙项目开发，只剩乙开发结论。
        let keywordDeveloperB = StarredOverview.groups(
            projects: [projectA, projectB], query: "结论", roleID: developerB.id)
        try check(keywordDeveloperB.first?.sections.first?.entries.map(\.message.text)
                  == ["乙开发结论"])
        // 项目筛选指着别的项目时交集为空，不把那一支硬拉进来。
        try check(StarredOverview.groups(projects: [projectA, projectB],
                                         projectID: projectB.id,
                                         roleID: developerA.id).isEmpty)
        try check(StarredOverview.groups(projects: [projectA, projectB],
                                         roleID: UUID()).isEmpty)
        try check(StarredOverview.groups(projects: [projectA, projectB]).count == 2)
    }

    func starredOverviewGroupsFilterByTimeRange() throws {
        // 收藏一览按时间范围筛：今天 / 最近 7 天 / 最近 30 天只留
        // 范围内的，口径和全局搜索一致；和发送者、关键字叠加；
        // 不传范围时和以前一样全部都列，没收藏的不混进来。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let day: TimeInterval = 24 * 3600
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.messages = [
            RelayMessage(isUser: true, text: "今天要点", starred: true, created: now),
            RelayMessage(isUser: false, text: "三天前要点", starred: true,
                         created: now.addingTimeInterval(-3 * day)),
            RelayMessage(isUser: false, text: "十天前要点", starred: true,
                         created: now.addingTimeInterval(-10 * day)),
            RelayMessage(isUser: false, text: "四十天前要点", starred: true,
                         created: now.addingTimeInterval(-40 * day)),
            RelayMessage(isUser: false, text: "没收藏别混进来", created: now),
        ]
        projectA.roles.replaceByID(developerA)
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        var businessB = try require(projectB.business)
        businessB.messages = [
            RelayMessage(isUser: false, text: "乙旧要点", starred: true,
                          created: now.addingTimeInterval(-40 * day)),
        ]
        projectB.roles.replaceByID(businessB)
        let projects = [projectA, projectB]
        func texts(_ groups: [StarredOverview.Group]) -> [String] {
            groups.first?.sections.first?.entries.map(\.message.text) ?? []
        }
        try check(StarredOverview.groups(projects: projects, now: now).count == 2)
        try check(texts(StarredOverview.groups(projects: projects, now: now))
                  == ["今天要点", "三天前要点", "十天前要点", "四十天前要点"])
        try check(texts(StarredOverview.groups(projects: projects,
                                               range: .today, now: now)) == ["今天要点"])
        try check(texts(StarredOverview.groups(projects: projects,
                                               range: .last7Days, now: now))
                  == ["今天要点", "三天前要点"])
        try check(texts(StarredOverview.groups(projects: projects,
                                               range: .last30Days, now: now))
                  == ["今天要点", "三天前要点", "十天前要点"])
        // 乙项目只有四十天前的收藏，最近 7 天里整个项目不成组。
        try check(StarredOverview.groups(projects: projects,
                                         range: .last7Days, now: now).count == 1)
        // 和发送者叠加：最近 7 天只看 AI 回复，只剩三天前要点。
        try check(texts(StarredOverview.groups(projects: projects, sender: .ai,
                                               range: .last7Days, now: now))
                  == ["三天前要点"])
        // 和关键字叠加：搜十天前再限最近 7 天，交集为空。
        try check(StarredOverview.groups(projects: projects, query: "十天前",
                                         range: .last7Days, now: now).isEmpty)
    }

    func starredOverviewGroupsFilterAttachmentsOnly() throws {
        // 收藏一览只看有附件：只留带了附件的收藏，附件为空数组
        // 不算带了，没收藏的不混进来；和发送者、关键字、时间
        // 范围叠加，关着时和以前一样全部都列。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let day: TimeInterval = 24 * 3600
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.messages = [
            RelayMessage(isUser: true, text: "带截图要点",
                         attachments: [RelayAttachment(name: "登录.png", isImage: true)],
                         starred: true, created: now),
            RelayMessage(isUser: false, text: "纯文字要点", starred: true,
                         created: now.addingTimeInterval(-3600)),
            RelayMessage(isUser: false, text: "空附件要点", attachments: [],
                         starred: true, created: now.addingTimeInterval(-7200)),
            RelayMessage(isUser: false, text: "没收藏别混进来",
                         attachments: [RelayAttachment(name: "报告.pdf", isImage: false)],
                         created: now),
        ]
        projectA.roles.replaceByID(developerA)
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        var businessB = try require(projectB.business)
        businessB.messages = [
            RelayMessage(isUser: false, text: "乙旧附件要点",
                          attachments: [RelayAttachment(name: "旧图.png", isImage: true)],
                          starred: true, created: now.addingTimeInterval(-40 * day)),
        ]
        projectB.roles.replaceByID(businessB)
        let projects = [projectA, projectB]
        func texts(_ groups: [StarredOverview.Group]) -> [String] {
            groups.first?.sections.first?.entries.map(\.message.text) ?? []
        }
        try check(texts(StarredOverview.groups(projects: projects, now: now))
                  == ["带截图要点", "纯文字要点", "空附件要点"])
        let withAttachments = StarredOverview.groups(projects: projects,
                                                     attachmentsOnly: true, now: now)
        try check(texts(withAttachments) == ["带截图要点"])
        try check(withAttachments.count == 2)
        // 和发送者叠加：只看 AI 回复又只看有附件，甲项目剩不下，
        // 只剩乙项目那条。
        let aiWithAttachments = StarredOverview.groups(projects: projects, sender: .ai,
                                                       attachmentsOnly: true, now: now)
        try check(aiWithAttachments.count == 1)
        try check(texts(aiWithAttachments) == ["乙旧附件要点"])
        // 和关键字叠加：搜纯文字再只看有附件，交集为空。
        try check(StarredOverview.groups(projects: projects, query: "纯文字",
                                         attachmentsOnly: true, now: now).isEmpty)
        // 和时间范围叠加：只看今天又只看有附件，乙项目旧的不成组。
        try check(StarredOverview.groups(projects: projects, range: .today,
                                         attachmentsOnly: true, now: now).count == 1)
    }

    func starredOverviewGroupsFilterByModel() throws {
        // 收藏一览按模型筛：只留那个模型答的收藏，用户消息和没记
        // 模型的老回复不算任何模型、筛了模型就不出现；和发送者、
        // 关键字叠加，不传模型时和以前一样全部都列，选了没有
        // 收藏的模型结果为空不报错。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var project = RelayProject(name: "甲项目", directory: "/tmp/a")
        var developer = try require(project.roles.first { $0.kind == .developer })
        developer.messages = [
            RelayMessage(isUser: false, text: "甲模型方案", starred: true,
                         created: now, model: "model-a"),
            RelayMessage(isUser: false, text: "乙模型方案", starred: true,
                         created: now.addingTimeInterval(-3600), model: "model-b"),
            RelayMessage(isUser: false, text: "没记模型的老回复", starred: true,
                         created: now.addingTimeInterval(-7200)),
            RelayMessage(isUser: true, text: "我定的口径", starred: true,
                         created: now.addingTimeInterval(-10800)),
            RelayMessage(isUser: false, text: "甲模型没收藏", created: now,
                         model: "model-a"),
        ]
        project.roles.replaceByID(developer)
        func texts(_ groups: [StarredOverview.Group]) -> [String] {
            groups.first?.sections.first?.entries.map(\.message.text) ?? []
        }
        try check(texts(StarredOverview.groups(projects: [project], now: now))
                  == ["甲模型方案", "乙模型方案", "没记模型的老回复", "我定的口径"])
        try check(texts(StarredOverview.groups(projects: [project], model: "model-a",
                                               now: now)) == ["甲模型方案"])
        try check(texts(StarredOverview.groups(projects: [project], model: "model-b",
                                               now: now)) == ["乙模型方案"])
        // 和关键字叠加：搜“方案”再限甲模型，只剩甲模型那条。
        try check(texts(StarredOverview.groups(projects: [project], query: "方案",
                                               model: "model-a", now: now))
                  == ["甲模型方案"])
        // 和发送者叠加：只看我的消息又限模型，交集为空。
        try check(StarredOverview.groups(projects: [project], sender: .mine,
                                         model: "model-a", now: now).isEmpty)
        try check(StarredOverview.groups(projects: [project], model: "不存在的模型",
                                         now: now).isEmpty)
    }

    func starredOverviewGroupsFilterCancelledOnly() throws {
        // 收藏一览只看已中止：只留中止后留下的半截回复收藏，
        // 答完的和没收藏的不混进来，没已中止收藏的项目不成
        // 组；和发送者、关键字叠加，关着时和以前一样全部都列。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.messages = [
            RelayMessage(isUser: false, text: "答到一半要点", starred: true,
                         created: now, cancelled: true),
            RelayMessage(isUser: false, text: "答完了要点", starred: true,
                         created: now.addingTimeInterval(-3600)),
            RelayMessage(isUser: true, text: "我的口径要点", starred: true,
                         created: now.addingTimeInterval(-7200)),
            RelayMessage(isUser: false, text: "没收藏别混进来",
                         created: now, cancelled: true),
        ]
        projectA.roles.replaceByID(developerA)
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        var businessB = try require(projectB.business)
        businessB.messages = [
            RelayMessage(isUser: false, text: "乙答完了要点", starred: true,
                         created: now),
        ]
        projectB.roles.replaceByID(businessB)
        let projects = [projectA, projectB]
        func texts(_ groups: [StarredOverview.Group]) -> [String] {
            groups.first?.sections.first?.entries.map(\.message.text) ?? []
        }
        try check(texts(StarredOverview.groups(projects: projects, now: now))
                  == ["答到一半要点", "答完了要点", "我的口径要点"])
        let cancelled = StarredOverview.groups(projects: projects,
                                               cancelledOnly: true, now: now)
        try check(texts(cancelled) == ["答到一半要点"])
        try check(cancelled.count == 1)
        // 和发送者叠加：只看我的消息又只看已中止，交集为空。
        try check(StarredOverview.groups(projects: projects, sender: .mine,
                                         cancelledOnly: true, now: now).isEmpty)
        // 和关键字叠加：搜答完了再只看已中止，交集为空。
        try check(StarredOverview.groups(projects: projects, query: "答完了",
                                         cancelledOnly: true, now: now).isEmpty)
    }

    func starredOverviewHasActiveFilterDetectsNonDefaults() throws {
        // 收藏一览一键清除筛选：全是默认时不给入口，任一处
        // 动过默认就算有筛选；关键字不算在这里，它有自己的
        // 清空按钮，清除筛选也不动它。
        try check(StarredOverview.hasActiveFilter() == false)
        try check(StarredOverview.hasActiveFilter(sender: .ai))
        try check(StarredOverview.hasActiveFilter(projectID: UUID()))
        try check(StarredOverview.hasActiveFilter(sort: .oldestFirst))
        try check(StarredOverview.hasActiveFilter(roleID: UUID()))
        try check(StarredOverview.hasActiveFilter(range: .today))
        try check(StarredOverview.hasActiveFilter(attachmentsOnly: true))
        try check(StarredOverview.hasActiveFilter(model: "gpt-5"))
        try check(StarredOverview.hasActiveFilter(cancelledOnly: true))
    }

    func starredOverviewFlattenedFollowsScreenOrder() throws {
        // 收藏一览键盘导航：扁平列按屏幕上的顺序排——项目、分支段
        // （按分支顺序，不是收藏时间交错）、段内最新在上；每行带
        // 消息所在的项目和分支，回车跳过去时不用再找。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var projectA = RelayProject(name: "甲项目", directory: "/tmp/a")
        var businessA = try require(projectA.business)
        businessA.messages = [
            RelayMessage(isUser: true, text: "主业务旧要点", starred: true, created: now),
            RelayMessage(isUser: false, text: "主业务新要点", starred: true,
                         created: now.addingTimeInterval(3600)),
            RelayMessage(isUser: false, text: "没收藏的别混进来",
                         created: now.addingTimeInterval(2 * 3600)),
        ]
        projectA.roles.replaceByID(businessA)
        var developerA = try require(projectA.roles.first { $0.kind == .developer })
        developerA.messages = [
            RelayMessage(isUser: false, text: "开发最新要点", starred: true,
                         created: now.addingTimeInterval(3 * 3600)),
        ]
        projectA.roles.replaceByID(developerA)
        var projectB = RelayProject(name: "乙项目", directory: "/tmp/b")
        var businessB = try require(projectB.business)
        businessB.messages = [
            RelayMessage(isUser: false, text: "乙项目要点", starred: true, created: now),
        ]
        projectB.roles.replaceByID(businessB)
        let items = StarredOverview.flattened(
            groups: StarredOverview.groups(projects: [projectA, projectB]))
        try check(items.map(\.message.text)
                  == ["主业务新要点", "主业务旧要点", "开发最新要点", "乙项目要点"])
        try check(items.map(\.projectID) == [projectA.id, projectA.id, projectA.id, projectB.id])
        try check(items.map(\.roleID) == [businessA.id, businessA.id, developerA.id, businessB.id])
        try check(StarredOverview.flattened(groups: []).isEmpty)
    }

    func starredOverviewMarkdownExportsShownEntries() throws {
        // 收藏一览导出 Markdown：按项目、分支分段（已归档注明），每条
        // 写发言人、回答模型和正文全文；用户消息剥掉角色前缀，附件
        // 列名字；搜了关键字时只导筛出来的，没收藏的不混进来。
        var project = RelayProject(name: "甲项目", directory: "/tmp/a")
        var business = try require(project.business)
        business.messages = [
            RelayMessage(isUser: true,
                         text: "[DevRelay 角色] 主业务\n[本轮请求]\n先定登录接口",
                         starred: true),
            RelayMessage(isUser: false, text: "接口定稿了", starred: true, model: "gpt-5"),
            RelayMessage(isUser: false, text: "没收藏的别混进来"),
        ]
        project.roles.replaceByID(business)
        var developer = try require(project.roles.first { $0.kind == .developer })
        developer.archived = true
        developer.messages = [
            RelayMessage(isUser: false, text: "归档分支的要点",
                         attachments: [RelayAttachment(name: "截图.png", isImage: true)],
                         starred: true),
        ]
        project.roles.replaceByID(developer)
        let groups = StarredOverview.groups(projects: [project])
        let markdown = StarredOverview.markdown(groups: groups, projects: [project])
        try check(markdown.hasPrefix("# 收藏一览\n"))
        try check(markdown.contains("共 3 条收藏。"))
        try check(markdown.contains("## 甲项目 · 3 条"))
        try check(markdown.contains("### 主业务 · 2 条"))
        try check(markdown.contains("### 开发（已归档） · 1 条"))
        try check(markdown.contains("#### 我的消息 · "))
        try check(markdown.contains("先定登录接口"))
        try check(!markdown.contains("[DevRelay 角色]"))
        try check(markdown.contains("#### AI 回复 · 模型：gpt-5 · "))
        try check(markdown.contains("接口定稿了"))
        try check(markdown.contains("- 附件：截图.png"))
        try check(!markdown.contains("没收藏的别混进来"))
        // 搜了关键字时导出的就是筛出来的那一条。
        let filtered = StarredOverview.groups(projects: [project], query: "接口定稿")
        let filteredMarkdown = StarredOverview.markdown(groups: filtered, projects: [project])
        try check(filteredMarkdown.contains("共 1 条收藏。"))
        try check(!filteredMarkdown.contains("先定登录接口"))
    }

    func starredOverviewSortOldestFirstReversesEntries() throws {
        // 收藏一览排序：默认最新在上，切最旧在上时段内倒过来，
        // 键盘导航和导出跟着走；没收藏的消息不混进来。
        let now = Date()
        var project = RelayProject(name: "甲项目", directory: "/tmp/a")
        var business = try require(project.business)
        business.messages = [
            RelayMessage(isUser: false, text: "新要点", starred: true,
                         created: now.addingTimeInterval(-3600)),
            RelayMessage(isUser: false, text: "老要点", starred: true,
                         created: now.addingTimeInterval(-2 * 86400)),
            RelayMessage(isUser: false, text: "中要点", starred: true,
                         created: now.addingTimeInterval(-7200)),
            RelayMessage(isUser: false, text: "没收藏的别混进来"),
        ]
        project.roles.replaceByID(business)
        let newest = StarredOverview.groups(projects: [project])
        try check(newest.first?.sections.first?.entries.map(\.message.text)
                  == ["新要点", "中要点", "老要点"])
        let oldest = StarredOverview.groups(projects: [project], sort: .oldestFirst)
        try check(oldest.first?.sections.first?.entries.map(\.message.text)
                  == ["老要点", "中要点", "新要点"])
        try check(StarredOverview.flattened(groups: oldest).map(\.message.text)
                  == ["老要点", "中要点", "新要点"])
        let markdown = StarredOverview.markdown(groups: oldest, projects: [project])
        let oldIndex = try require(markdown.range(of: "老要点")).lowerBound
        let newIndex = try require(markdown.range(of: "新要点")).lowerBound
        try check(oldIndex < newIndex)
    }

    func toggleStarredAcrossProjects() async throws {
        // 收藏一览里取消别的项目的收藏：以前 toggleStarred 只查当前
        // 项目，别的项目的星标点了没反应；现在按消息所在的项目处理，
        // 当前项目不被切走。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "已处理。")
        }
        store.addProject(name: "甲", directory: directory.path)
        let projectA = try require(store.project)
        let dirB = directory.appending(path: "b")
        try FileManager.default.createDirectory(at: dirB, withIntermediateDirectories: true)
        store.addProject(name: "乙", directory: dirB.path)
        let projectB = try require(store.project)
        let roleB = try require(store.role)
        try check(store.send("乙的要点"))
        try await waitForTurns(store)
        let messageB = try require(store.data.projects.first { $0.id == projectB.id }?
            .role(roleB.id)?.messages.first { $0.isUser })
        store.toggleStarred(messageID: messageB.id, for: roleB.id, in: projectB.id)
        func starredB() -> Bool? {
            store.data.projects.first { $0.id == projectB.id }?
                .role(roleB.id)?.messages.first { $0.id == messageB.id }?.starred
        }
        try check(starredB() == true)
        // 切回项目甲，再取消项目乙的收藏。
        store.selectProject(projectA.id)
        store.toggleStarred(messageID: messageB.id, for: roleB.id, in: projectB.id)
        try check(starredB() == false)
        try check(store.project?.id == projectA.id)
        // 不存在的消息不报错、不动数据。
        store.toggleStarred(messageID: UUID(), for: roleB.id, in: projectB.id)
        try check(starredB() == false)
    }

    func clearFinishedCardsKeepsAwaitingAndSent() async throws {
        // 清理已完成交接卡：只删已回传和已撤销的，待确认和等待回传
        // （已送达）的留着；没有可清的返回 0。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "已处理。")
        }
        store.addProject(name: "样本", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        for title in ["跑完的", "撤销的", "待确认的"] {
            store.saveCard(RelayCard(source: business.id, target: developer.id,
                                     title: title, brief: "做\(title)"))
        }
        let cards = try require(store.project).cards
        try check(cards.count == 3)
        store.confirmCard(cards[0].id)
        try await waitForTurns(store)
        // 任务卡跑完是已送达（.sent，等回传），同时生成一张待确认的
        // 回传卡；把回传卡也确认跑完，原任务卡才置为已回传（.returned），
        // 回传卡本身置为已送达。
        let resultCard = try require(store.project).cards.first { $0.kind == .result }
        store.confirmCard(try require(resultCard).id)
        try await waitForTurns(store)
        store.cancelCard(cards[1].id)
        // 跑完的原任务卡已回传、回传卡已送达等审核，撤销的已撤销，
        // 第三张还待确认。
        let before = try require(store.project).cards
        try check(before.count == 4)
        try check(before.first { $0.id == cards[0].id }?.status == .returned)
        try check(store.clearFinishedCards(in: project.id) == 2)
        let after = try require(store.project).cards
        try check(after.count == 2)
        try check(after.allSatisfy { [.pending, .sent].contains($0.status) })
        try check(after.contains { $0.id == cards[2].id })
        // 再清一次没有可清的，不报错。
        try check(store.clearFinishedCards(in: project.id) == 0)
        try check(store.clearFinishedCards(in: UUID()) == 0)
    }

    func quickSwitchFiltersByNote() throws {
        // ⌘K 按备注找分支：备注写着负责什么，只记得负责什么、忘了分支
        // 叫什么时敲备注里的词也能跳过去；和侧边栏分支搜索同一口径。
        let projectID = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "示例", projectID: projectID,
                            model: "gpt-5", pending: 0, archived: false, note: "只管登录和支付"),
            QuickSwitchItem(id: UUID(), name: "测试", project: "示例", projectID: projectID,
                            model: "claude", pending: 0, archived: false, note: "回归和冒烟"),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "示例", projectID: projectID,
                            model: "gpt-5", pending: 0, archived: false),
        ]
        try check(QuickSwitch.filter(items, query: "支付").map(\.name) == ["开发"])
        try check(QuickSwitch.filter(items, query: "冒烟").map(\.name) == ["测试"])
        try check(QuickSwitch.filter(items, query: "不存在的备注").isEmpty)
        // 名字、项目名、模型名的老口径不变。
        try check(QuickSwitch.filter(items, query: "开发").map(\.name) == ["开发"])
        try check(QuickSwitch.filter(items, query: "").count == 3)
    }

    func quickSwitchFiltersByProjectNote() throws {
        // ⌘K 按项目备注找分支：只记得项目是干嘛的、忘了叫什么时，敲
        // 项目备注里的词把那个项目的分支都列出来挑；别的项目不混进来，
        // 分支备注和名字的老口径不变。
        let projectA = UUID()
        let projectB = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "甲项目", projectID: projectA,
                            model: "gpt-5", pending: 0, archived: false,
                            projectNote: "大众三期数据管理"),
            QuickSwitchItem(id: UUID(), name: "测试", project: "甲项目", projectID: projectA,
                            model: "claude", pending: 0, archived: false,
                            projectNote: "大众三期数据管理"),
            QuickSwitchItem(id: UUID(), name: "开发", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: false,
                            projectNote: "埃泰克需求模块"),
        ]
        let hits = QuickSwitch.filter(items, query: "数据管理")
        try check(hits.count == 2)
        try check(Set(hits.map(\.name)) == ["开发", "测试"])
        try check(hits.allSatisfy { $0.projectID == projectA })
        try check(QuickSwitch.filter(items, query: "需求模块").map(\.project) == ["乙项目"])
        try check(QuickSwitch.filter(items, query: "不存在的备注").isEmpty)
        try check(QuickSwitch.filter(items, query: "开发").count == 2)
    }

    func quickSwitchFiltersUnreadOnly() throws {
        // ⌘K 只看未读：只留有未读的分支，项目分组顺序不变；
        // 和查询叠加时两边都算数，关着时和以前一样全列。
        let projectA = UUID()
        let projectB = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "甲项目", projectID: projectA,
                            model: "gpt-5", pending: 0, archived: false, unread: 2),
            QuickSwitchItem(id: UUID(), name: "测试", project: "甲项目", projectID: projectA,
                            model: "claude", pending: 0, archived: false, unread: 0),
            QuickSwitchItem(id: UUID(), name: "开发", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: false, unread: 1),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: true, unread: 3),
        ]
        try check(QuickSwitch.filter(items, query: "").count == 4)
        let unread = QuickSwitch.filter(items, query: "", unreadOnly: true)
        try check(unread.map(\.project) == ["甲项目", "乙项目", "乙项目"])
        try check(unread.map(\.name) == ["开发", "开发", "主业务"])
        try check(unread.allSatisfy { $0.unread > 0 })
        try check(QuickSwitch.filter(items, query: "测试", unreadOnly: true).isEmpty)
        try check(QuickSwitch.filter(items, query: "开发", unreadOnly: true).count == 2)
        try check(QuickSwitch.filter(items, query: "测试").map(\.name) == ["测试"])
    }

    func quickSwitchFiltersPendingOnly() throws {
        // ⌘K 只看待确认：只留有待确认卡的分支，项目分组顺序不变；
        // 和查询、只看未读叠加时都算数，关着时和以前一样全列。
        let projectA = UUID()
        let projectB = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "甲项目", projectID: projectA,
                            model: "gpt-5", pending: 2, archived: false, unread: 1),
            QuickSwitchItem(id: UUID(), name: "测试", project: "甲项目", projectID: projectA,
                            model: "claude", pending: 0, archived: false, unread: 3),
            QuickSwitchItem(id: UUID(), name: "开发", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 1, archived: false, unread: 0),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: true, unread: 0),
        ]
        try check(QuickSwitch.filter(items, query: "").count == 4)
        let pending = QuickSwitch.filter(items, query: "", pendingOnly: true)
        try check(pending.map(\.project) == ["甲项目", "乙项目"])
        try check(pending.map(\.name) == ["开发", "开发"])
        try check(pending.allSatisfy { $0.pending > 0 })
        try check(QuickSwitch.filter(items, query: "测试", pendingOnly: true).isEmpty)
        try check(QuickSwitch.filter(items, query: "开发", pendingOnly: true).count == 2)
        // 两个开关叠加：既有未读又有待确认的只剩甲项目开发。
        let both = QuickSwitch.filter(items, query: "", unreadOnly: true, pendingOnly: true)
        try check(both.map(\.project) == ["甲项目"])
        try check(QuickSwitch.filter(items, query: "测试").map(\.name) == ["测试"])
    }

    func quickSwitchFiltersRunningOnly() throws {
        // ⌘K 只看执行中：只留正在跑的分支，项目分组顺序不变；
        // 和查询、只看未读、只看待确认叠加时都算数，关着时
        // 和以前一样全列。
        let projectA = UUID()
        let projectB = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "甲项目", projectID: projectA,
                            model: "gpt-5", pending: 2, archived: false, running: true, unread: 1),
            QuickSwitchItem(id: UUID(), name: "测试", project: "甲项目", projectID: projectA,
                            model: "claude", pending: 0, archived: false, unread: 3),
            QuickSwitchItem(id: UUID(), name: "开发", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: false, running: true, unread: 0),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: true, unread: 0),
        ]
        try check(QuickSwitch.filter(items, query: "").count == 4)
        let running = QuickSwitch.filter(items, query: "", runningOnly: true)
        try check(running.map(\.project) == ["甲项目", "乙项目"])
        try check(running.map(\.name) == ["开发", "开发"])
        try check(running.allSatisfy { $0.running })
        try check(QuickSwitch.filter(items, query: "测试", runningOnly: true).isEmpty)
        try check(QuickSwitch.filter(items, query: "开发", runningOnly: true).count == 2)
        // 和只看待确认叠加：正在跑又有卡等着审的只剩甲项目开发。
        let runningPending = QuickSwitch.filter(items, query: "",
                                                pendingOnly: true, runningOnly: true)
        try check(runningPending.map(\.project) == ["甲项目"])
        // 三个开关叠加：正在跑、有未读又有待确认的还是甲项目开发。
        let all = QuickSwitch.filter(items, query: "", unreadOnly: true,
                                     pendingOnly: true, runningOnly: true)
        try check(all.map(\.project) == ["甲项目"])
    }

    func quickSwitchFiltersDraftOnly() throws {
        // ⌘K 只看草稿：只留留着未发送草稿的分支，项目分组顺序
        // 不变、归档的沉底；和查询、只看未读、只看待确认、只看
        // 执行中叠加时都算数，关着时和以前一样全列。
        let projectA = UUID()
        let projectB = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "甲项目", projectID: projectA,
                            model: "gpt-5", pending: 1, archived: false, unread: 2, draft: true),
            QuickSwitchItem(id: UUID(), name: "测试", project: "甲项目", projectID: projectA,
                            model: "claude", pending: 0, archived: false, unread: 3),
            QuickSwitchItem(id: UUID(), name: "开发", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: false, running: true, draft: true),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: true, draft: true),
        ]
        try check(QuickSwitch.filter(items, query: "").count == 4)
        let drafts = QuickSwitch.filter(items, query: "", draftOnly: true)
        try check(drafts.map(\.project) == ["甲项目", "乙项目", "乙项目"])
        try check(drafts.map(\.name) == ["开发", "开发", "主业务"])
        try check(drafts.allSatisfy { $0.draft })
        try check(QuickSwitch.filter(items, query: "测试", draftOnly: true).isEmpty)
        // 和只看未读叠加：有草稿又有未读的只剩甲项目开发。
        try check(QuickSwitch.filter(items, query: "", unreadOnly: true,
                                     draftOnly: true).map(\.project) == ["甲项目"])
        // 和只看待确认叠加：有草稿又有卡等着审的还是甲项目开发。
        try check(QuickSwitch.filter(items, query: "", pendingOnly: true,
                                     draftOnly: true).map(\.project) == ["甲项目"])
        // 和只看执行中叠加：有草稿又正在跑的只剩乙项目开发。
        let draftRunning = QuickSwitch.filter(items, query: "",
                                              runningOnly: true, draftOnly: true)
        try check(draftRunning.map(\.project) == ["乙项目"] && draftRunning.map(\.name) == ["开发"])
    }

    func quickSwitchFiltersPinnedOnly() throws {
        // ⌘K 只看置顶：只留置顶的分支，项目分组顺序不变、归档
        // 的沉底；和查询、只看未读、只看草稿叠加时都算数，
        // 关着时和以前一样全列。
        let projectA = UUID()
        let projectB = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "甲项目", projectID: projectA,
                            model: "gpt-5", pending: 0, archived: false, unread: 2,
                            draft: true, pinned: true),
            QuickSwitchItem(id: UUID(), name: "测试", project: "甲项目", projectID: projectA,
                            model: "claude", pending: 0, archived: false, unread: 3),
            QuickSwitchItem(id: UUID(), name: "开发", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: false, pinned: true),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: true, pinned: true),
        ]
        try check(QuickSwitch.filter(items, query: "").count == 4)
        let pinned = QuickSwitch.filter(items, query: "", pinnedOnly: true)
        try check(pinned.map(\.project) == ["甲项目", "乙项目", "乙项目"])
        try check(pinned.map(\.name) == ["开发", "开发", "主业务"])
        try check(pinned.allSatisfy { $0.pinned })
        try check(QuickSwitch.filter(items, query: "测试", pinnedOnly: true).isEmpty)
        // 和只看未读叠加：置顶又有未读的只剩甲项目开发。
        try check(QuickSwitch.filter(items, query: "", unreadOnly: true,
                                     pinnedOnly: true).map(\.project) == ["甲项目"])
        // 和只看草稿叠加：置顶又留着草稿的还是甲项目开发。
        try check(QuickSwitch.filter(items, query: "", draftOnly: true,
                                     pinnedOnly: true).map(\.project) == ["甲项目"])
    }

    func quickSwitchFiltersArchivedOnly() throws {
        // ⌘K 只看已归档：只留已归档的分支，项目分组顺序不变；
        // 和查询、只看置顶、只看未读叠加时都算数，关着时和
        // 以前一样全列。
        let projectA = UUID()
        let projectB = UUID()
        let items = [
            QuickSwitchItem(id: UUID(), name: "开发", project: "甲项目", projectID: projectA,
                            model: "gpt-5", pending: 0, archived: false, unread: 2,
                            pinned: true),
            QuickSwitchItem(id: UUID(), name: "旧需求", project: "甲项目", projectID: projectA,
                            model: "claude", pending: 0, archived: true, unread: 1),
            QuickSwitchItem(id: UUID(), name: "开发", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: false),
            QuickSwitchItem(id: UUID(), name: "主业务", project: "乙项目", projectID: projectB,
                            model: "gpt-5", pending: 0, archived: true, pinned: true),
        ]
        try check(QuickSwitch.filter(items, query: "").count == 4)
        let archived = QuickSwitch.filter(items, query: "", archivedOnly: true)
        try check(archived.map(\.project) == ["甲项目", "乙项目"])
        try check(archived.map(\.name) == ["旧需求", "主业务"])
        try check(archived.allSatisfy { $0.archived })
        try check(QuickSwitch.filter(items, query: "开发", archivedOnly: true).isEmpty)
        // 和只看置顶叠加：已归档又置顶的只剩乙项目主业务。
        try check(QuickSwitch.filter(items, query: "", pinnedOnly: true,
                                     archivedOnly: true).map(\.project) == ["乙项目"])
        // 和只看未读叠加：已归档又有未读的只剩甲项目旧需求。
        try check(QuickSwitch.filter(items, query: "", unreadOnly: true,
                                     archivedOnly: true).map(\.name) == ["旧需求"])
    }

    func quickSwitchHasActiveOnlyFilterDetectsSwitches() throws {
        // ⌘K 一键清除筛选：六个只看开关全关时不给入口，任一
        // 开着就算有筛选；查询词不算在这里，它有自己的清空
        // 按钮，清除筛选也不动它。
        try check(QuickSwitch.hasActiveOnlyFilter() == false)
        try check(QuickSwitch.hasActiveOnlyFilter(unreadOnly: true))
        try check(QuickSwitch.hasActiveOnlyFilter(pendingOnly: true))
        try check(QuickSwitch.hasActiveOnlyFilter(runningOnly: true))
        try check(QuickSwitch.hasActiveOnlyFilter(draftOnly: true))
        try check(QuickSwitch.hasActiveOnlyFilter(pinnedOnly: true))
        try check(QuickSwitch.hasActiveOnlyFilter(archivedOnly: true))
    }

    func duplicateCardCopiesTaskAsPending() async throws {
        // 复制一张任务卡：副本是新的待确认卡，口令、验收、备注照搬，
        // 验收勾选清零，原卡不动；回传卡不复制，绑着原任务关联会串账。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "已处理。")
        }
        store.addProject(name: "样本", directory: directory.path)
        let project = try require(store.project)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: business.id, target: developer.id,
                                 title: "复查登录", brief: "按验收条件复查",
                                 acceptance: "- 能登录\n- 有报错提示", note: "等开发回传"))
        let original = try require(store.project?.cards.first)
        store.toggleAcceptanceItem(cardID: original.id, index: 0)
        let copyID = try require(store.duplicateCard(original.id, in: project.id))
        try check(copyID != original.id)
        let cards = try require(store.project).cards
        try check(cards.count == 2)
        let copy = try require(cards.first { $0.id == copyID })
        try check(copy.status == .pending)
        try check(copy.source == business.id && copy.target == developer.id)
        try check(copy.title == "复查登录" && copy.brief == "按验收条件复查")
        try check(copy.acceptance == "- 能登录\n- 有报错提示" && copy.note == "等开发回传")
        try check(copy.checkedAcceptance.isEmpty)
        try check(copy.original == nil)
        // 原卡的勾选还在，没被副本带走或清掉。
        try check(cards.first { $0.id == original.id }?.checkedAcceptance == [0])
        // 回传卡不复制：确认原卡跑完生成的回传卡绑着原任务关联。
        store.confirmCard(original.id)
        try await waitForTurns(store)
        let result = try require(store.project?.cards.first { $0.kind == .result })
        try check(store.duplicateCard(result.id, in: project.id) == nil)
        try check(store.project?.cards.count == 3)
        // 不存在的卡不复制、不报错。
        try check(store.duplicateCard(UUID(), in: project.id) == nil)
    }

    func sendKeyPreferencePersists() throws {
        // 发送键偏好：默认回车发送；关掉后回车只换行、⌘+回车发送；
        // 偏好存在 UserDefaults，重启后还在；读不懂的值回默认。
        try check(SendKeyPreference.decode(nil) == true)
        try check(SendKeyPreference.decode("enter") == true)
        try check(SendKeyPreference.decode("commandEnter") == false)
        try check(SendKeyPreference.decode("乱写的") == true)
        let previous = UserDefaults.standard.string(forKey: SendKeyPreference.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: SendKeyPreference.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: SendKeyPreference.defaultsKey)
            }
        }
        UserDefaults.standard.removeObject(forKey: SendKeyPreference.defaultsKey)
        try check(SendKeyPreference.load() == true)
        SendKeyPreference.save(false)
        try check(SendKeyPreference.load() == false)
        SendKeyPreference.save(true)
        try check(SendKeyPreference.load() == true)
    }

    func cardGroupingSortsOldestAndNewestFirst() throws {
        // 交接卡排序：默认最老优先、先来先办；切到最新优先时顺序反过来。
        let now = Date()
        let cards = [
            RelayCard(source: UUID(), target: UUID(), title: "中", brief: "中",
                      created: now.addingTimeInterval(-86400)),
            RelayCard(source: UUID(), target: UUID(), title: "老", brief: "老",
                      created: now.addingTimeInterval(-2 * 86400)),
            RelayCard(source: UUID(), target: UUID(), title: "新", brief: "新", created: now),
        ]
        try check(CardGrouping.sorted(cards: cards, order: .oldestFirst).map(\.title) == ["老", "中", "新"])
        try check(CardGrouping.sorted(cards: cards, order: .newestFirst).map(\.title) == ["新", "中", "老"])
    }

    func cancelCurrentTurnStopsRunningTurn() async throws {
        // ⌘. 停止当前轮次：正在执行的轮次停下来，没在执行时什么都不做；
        // 停完可以继续发送。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, context in
            if await attempts.next() > 1 { return AgentReply(text: "第二条已收到。") }
            for _ in 0..<600 {
                if context.cancellation.isCancelled || Task.isCancelled { throw CancellationError() }
                try await Task.sleep(for: .milliseconds(10))
            }
            return AgentReply(text: "不该出现。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        // 没在执行时点停止：什么都不做，也不报错。
        store.cancelCurrentTurn()
        try check(!store.isRunning(role.id))
        try check(store.send("慢慢写"))
        try await Task.sleep(for: .milliseconds(50))
        try check(store.isRunning(role.id))
        store.cancelCurrentTurn()
        try await waitForTurns(store)
        try check(!store.isRunning(role.id))
        try check(store.role?.messages.count == 1)
        try check(store.role?.messages.first?.isUser == true)
        try check(store.send("再发一条"))
        try await waitForTurns(store)
        try check(store.role?.messages.count == 3)
        try check(store.role?.messages.last?.text == "第二条已收到。")
    }

    func modelAvailabilityWarnsWhenDisabledOrRemoved() throws {
        // 模型已停用或已移除时侧边栏先警告：原生模型被移除、启用的自配模型
        // 被停用时各一句；没选模型、沿用默认、模型正常时不警告。
        let connection = ModelConnection(id: UUID(), name: "本地", endpoint: "https://example.com",
                                         enabledModels: ["m1"])
        let catalog = ModelCatalog(connections: [connection], nativeModels: ["codex": ["gpt-5"]])
        var native = RelayRole(kind: .developer)
        native.model = "gpt-5"
        try check(ModelAvailability.warning(for: native, catalog: catalog) == nil)
        native.model = "gpt-9"
        try check(ModelAvailability.warning(for: native, catalog: catalog) == "模型已移除")
        native.model = ""
        try check(ModelAvailability.warning(for: native, catalog: catalog) == nil)
        var compatible = RelayRole(kind: .developer)
        compatible.provider = .compatible
        compatible.modelConnectionID = connection.id
        compatible.model = "m1"
        try check(ModelAvailability.warning(for: compatible, catalog: catalog) == nil)
        compatible.model = "m2"
        try check(ModelAvailability.warning(for: compatible, catalog: catalog) == "模型已停用")
        compatible.modelConnectionID = nil
        try check(ModelAvailability.warning(for: compatible, catalog: catalog) == nil)
    }

    func modelAvailabilityBlocksSendWhenUnusable() throws {
        // 输入框直接拦住：和 resolvedRole 同一条判断，模型已移除、已停用、
        // 自配模型没绑接入或没选模型时都给一句原因；能发时为 nil。
        let connection = ModelConnection(id: UUID(), name: "本地", endpoint: "https://example.com",
                                         enabledModels: ["m1"])
        let catalog = ModelCatalog(connections: [connection], nativeModels: ["codex": ["gpt-5"]])
        var native = RelayRole(kind: .developer)
        native.model = "gpt-5"
        try check(ModelAvailability.sendBlockedReason(for: native, catalog: catalog) == nil)
        native.model = "gpt-9"
        try check(ModelAvailability.sendBlockedReason(for: native, catalog: catalog) == "模型已移除")
        native.model = ""
        try check(ModelAvailability.sendBlockedReason(for: native, catalog: catalog) == nil)
        var compatible = RelayRole(kind: .developer)
        compatible.provider = .compatible
        compatible.modelConnectionID = connection.id
        compatible.model = "m1"
        try check(ModelAvailability.sendBlockedReason(for: compatible, catalog: catalog) == nil)
        compatible.model = "m2"
        try check(ModelAvailability.sendBlockedReason(for: compatible, catalog: catalog) == "模型已停用")
        compatible.model = ""
        try check(ModelAvailability.sendBlockedReason(for: compatible, catalog: catalog) == "未选择模型")
        compatible.modelConnectionID = nil
        compatible.model = "m1"
        try check(ModelAvailability.sendBlockedReason(for: compatible, catalog: catalog) == "未选择模型")
    }

    func cardOverdueOldestDaysForRole() throws {
        // 侧边栏超期天数：只算发给这个分支、待确认且放超过一天的卡，取最老的一张；
        // 刚放的、已发送的、别的分支的不算。
        let now = Date()
        let dev = UUID()
        let tester = UUID()
        let oldDev = RelayCard(source: UUID(), target: dev, title: "老", brief: "老",
                               status: .pending, created: now.addingTimeInterval(-2 * 86400 - 3600))
        let olderDev = RelayCard(source: UUID(), target: dev, title: "更老", brief: "更老",
                                 status: .pending, created: now.addingTimeInterval(-3 * 86400))
        let freshDev = RelayCard(source: UUID(), target: dev, title: "新", brief: "新",
                                 status: .pending, created: now.addingTimeInterval(-3600))
        let sentDev = RelayCard(source: UUID(), target: dev, title: "已发", brief: "已发",
                                status: .sent, created: now.addingTimeInterval(-5 * 86400))
        let oldTester = RelayCard(source: UUID(), target: tester, title: "测试的", brief: "测试的",
                                  status: .pending, created: now.addingTimeInterval(-4 * 86400))
        let cards = [oldDev, olderDev, freshDev, sentDev, oldTester]
        try check(CardOverdue.oldestDays(for: dev, in: cards, now: now) == 3)
        try check(CardOverdue.oldestDays(for: tester, in: cards, now: now) == 4)
        try check(CardOverdue.oldestDays(for: dev, in: [freshDev, sentDev], now: now) == nil)
    }

    func dataBackupRoundTripPreservesData() throws {
        // 数据备份导出与恢复：整份数据导成 JSON 再解回来，项目、分支、消息、
        // 卡片、模板都在，换电脑前导一份不会丢东西。
        var project = RelayProject(name: "示例", directory: "/tmp", note: "说明")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.lastRole = developer.id
        var businessCopy = business
        businessCopy.messages.append(RelayMessage(
            isUser: false, text: "回复", attachments: [RelayAttachment(name: "图.png", isImage: true)],
            starred: true))
        project.roles.replaceByID(businessCopy)
        let card = RelayCard(source: business.id, target: developer.id, title: "落地登录",
                             brief: "做", acceptance: "- 能登录", checkedAcceptance: [0])
        project.cards = [card]
        let template = PromptTemplate(title: "派单", body: "给开发派单")
        let data = RelayData(projects: [project], lastProject: project.id, promptTemplates: [template])
        let restored = try DataBackup.restore(from: DataBackup.export(data))
        try check(restored.projects.count == 1)
        let restoredProject = try require(restored.projects.first)
        try check(restoredProject.name == "示例")
        try check(restoredProject.note == "说明")
        try check(restoredProject.lastRole == developer.id)
        try check(restoredProject.cards.first?.title == "落地登录")
        try check(restoredProject.cards.first?.acceptance == "- 能登录")
        try check(restoredProject.cards.first?.checkedAcceptance == [0])
        let restoredBusiness = try require(restoredProject.business)
        try check(restoredBusiness.messages.first?.starred == true)
        try check(restoredBusiness.messages.first?.attachments?.first?.name == "图.png")
        try check(restored.lastProject == project.id)
        try check(restored.promptTemplates.first?.title == "派单")
        try check(restored.promptTemplates.first?.body == "给开发派单")
    }

    func dataBackupRestoreRejectsInvalidData() throws {
        // 恢复备份：不是 JSON、JSON 形状不对时都抛错，调用方不动现有数据。
        var threwOnGarbage = false
        do {
            _ = try DataBackup.restore(from: Data("不是 JSON".utf8))
        } catch {
            threwOnGarbage = true
        }
        try check(threwOnGarbage)
        var threwOnWrongShape = false
        do {
            _ = try DataBackup.restore(from: Data("[1, 2]".utf8))
        } catch {
            threwOnWrongShape = true
        }
        try check(threwOnWrongShape)
    }

    func backupImportReplacesProjectsAndRecoversSendingCards() throws {
        // 从备份恢复：现有项目被备份里的项目整体替换，正在发送中的卡按启动
        // 恢复的规矩置为待核对，选中的项目切到备份里的第一个。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "项目 A", directory: directory.path)
        var projectB = RelayProject(name: "项目 B", directory: directory.path)
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [RelayCard(source: businessB.id, target: developerB.id,
                                    title: "发送中", brief: "做", status: .sending)]
        let raw = try DataBackup.export(RelayData(projects: [projectB], lastProject: projectB.id))
        try store.importBackup(raw)
        try check(store.data.projects.map(\.id) == [projectB.id])
        try check(store.data.projects.first?.cards.first?.status == .uncertain)
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == projectB.business?.id)
    }

    func globalSearchFindsAcrossProjects() throws {
        // 全局搜索跨项目：按项目顺序、项目内按分支顺序返回命中，每行带项目名；
        // 已归档的分支不搜；空查询不返回。
        var projectA = RelayProject(name: "项目 A", directory: "/tmp")
        let businessA = try require(projectA.business)
        addMessage("登录表单要加验证码", to: businessA.id, in: &projectA)
        var projectB = RelayProject(name: "项目 B", directory: "/tmp")
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        addMessage("验证码接口已接好", to: developerB.id, in: &projectB, isUser: false)
        let hits = GlobalSearch.search(in: [projectA, projectB], query: "验证码")
        try check(hits.map(\.projectName) == ["项目 A", "项目 B"])
        try check(hits.map(\.roleName) == [businessA.name, developerB.name])
        try check(GlobalSearch.search(in: [projectA, projectB], query: "").isEmpty)
        var archivedDeveloper = developerB
        archivedDeveloper.archived = true
        projectB.roles.replaceByID(archivedDeveloper)
        let filtered = GlobalSearch.search(in: [projectA, projectB], query: "验证码")
        try check(filtered.map(\.projectName) == ["项目 A"])
    }

    func globalSearchCardsAcrossProjects() throws {
        // 全局搜索跨项目搜卡：按项目顺序返回命中，每张卡带项目名；
        // 接收分支已归档的卡不搜。
        var projectA = RelayProject(name: "项目 A", directory: "/tmp")
        let businessA = try require(projectA.business)
        let developerA = try require(projectA.roles.first { $0.kind == .developer })
        projectA.cards = [RelayCard(source: businessA.id, target: developerA.id, title: "落地登录", brief: "做")]
        var projectB = RelayProject(name: "项目 B", directory: "/tmp")
        let businessB = try require(projectB.business)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        projectB.cards = [RelayCard(source: businessB.id, target: developerB.id, title: "落地注册", brief: "做")]
        let hits = GlobalSearch.searchCards(in: [projectA, projectB], query: "落地")
        try check(hits.map(\.projectName) == ["项目 A", "项目 B"])
        try check(hits.map(\.card.title) == ["落地登录", "落地注册"])
        var archivedDeveloper = developerB
        archivedDeveloper.archived = true
        projectB.roles.replaceByID(archivedDeveloper)
        let filtered = GlobalSearch.searchCards(in: [projectA, projectB], query: "落地")
        try check(filtered.map(\.projectName) == ["项目 A"])
    }

    func jumpToMessageAcrossProjectsSwitchesProject() throws {
        // 全局搜索跨项目跳消息：先切项目、再切分支，再把消息 id 交给对话视图去滚。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "项目 A", directory: directory.path)
        store.addProject(name: "项目 B", directory: directory.path)
        let projectB = try require(store.project)
        let developerB = try require(projectB.roles.first { $0.kind == .developer })
        let messageID = UUID()
        store.jumpToMessage(messageID, in: developerB.id, to: projectB.id)
        try check(store.selectedProjectID == projectB.id)
        try check(store.selectedRoleID == developerB.id)
        try check(store.jumpToMessageID == messageID)
    }

    func branchAttachmentMessageIDResolves() throws {
        // 附件一览定位到消息：条目记的第几条消息能取到那条消息的 id，
        // 越界返回 nil，不会因为下标不对跳错地方。
        let first = RelayMessage(isUser: true, text: "看这张图",
                                 attachments: [RelayAttachment(name: "图.png", isImage: true)])
        let second = RelayMessage(isUser: false, text: "收到",
                                  attachments: [RelayAttachment(name: "文档.pdf", isImage: false)])
        let messages = [first, second]
        let entries = BranchAttachments.collect(from: messages)
        try check(entries.count == 2)
        try check(BranchAttachments.messageID(of: entries[0], in: messages) == first.id)
        try check(BranchAttachments.messageID(of: entries[1], in: messages) == second.id)
        let outOfRange = BranchAttachmentEntry(attachment: RelayAttachment(name: "x", isImage: false),
                                               messageIndex: 9, snippet: "x", isUserMessage: true)
        try check(BranchAttachments.messageID(of: outOfRange, in: messages) == nil)
    }

    func cardMarkdownFormatsSingleCard() throws {
        // 单张卡的 Markdown：标题、状态、路由、口令、验收都在；口令或验收
        // 为空时不写空行，贴出去不留白行。
        let card = RelayCard(source: UUID(), target: UUID(), title: "落地登录",
                             brief: "实现登录表单", acceptance: "- 能登录\n- 失败有提示")
        let text = CardExport.cardMarkdown(card: card, sourceName: "主业务", targetName: "开发")
        try check(text.contains("# 落地登录"))
        try check(text.contains("- 状态：待确认"))
        try check(text.contains("- 路由：主业务 → 开发"))
        try check(text.contains("- 口令：实现登录表单"))
        try check(text.contains("- 验收：- 能登录\n- 失败有提示"))
        let bare = RelayCard(source: UUID(), target: UUID(), title: "空卡", brief: "")
        let bareText = CardExport.cardMarkdown(card: bare, sourceName: "主业务", targetName: "开发")
        try check(!bareText.contains("口令"))
        try check(!bareText.contains("验收"))
    }

    func unreadJumpFindsFirstUnread() throws {
        // 第一条未读：已读数是点开前记下的，读到哪就从下一条开始算；全部读过、
        // 旧数据没有已读数、没有消息时都没有未读。
        let messages = (1...3).map { RelayMessage(isUser: false, text: "第\($0)条") }
        let first = try require(UnreadJump.firstUnread(in: messages, readCount: 0))
        try check(first.id == messages[0].id)
        try check(first.count == 3)
        let second = try require(UnreadJump.firstUnread(in: messages, readCount: 1))
        try check(second.id == messages[1].id)
        try check(second.count == 2)
        try check(UnreadJump.firstUnread(in: messages, readCount: 3) == nil)
        try check(UnreadJump.firstUnread(in: messages, readCount: nil) == nil)
        try check(UnreadJump.firstUnread(in: [], readCount: 0) == nil)
    }

    func nextUnreadCyclesAcrossProjects() throws {
        // 下一个未读分支：按项目顺序、项目内侧边栏顺序从当前分支往后找，
        // 到头绕回开头；已归档分支和当前分支本身不算，没有未读时为 nil。
        var first = RelayProject(name: "甲", directory: "/tmp")
        var second = RelayProject(name: "乙", directory: "/tmp")
        let firstBusiness = try require(first.business)
        let firstDeveloper = try require(first.roles.first { $0.kind == .developer })
        let secondTester = try require(second.roles.first { $0.kind == .tester })
        // 新分支 readCount 初始是 0，加了消息就算未读。
        addMessage("甲开发的新消息", to: firstDeveloper.id, in: &first)
        addMessage("乙测试的新消息", to: secondTester.id, in: &second)
        // 从甲主业务出发：先到甲开发，再到乙测试，再绕回甲开发。
        var next = try require(UnreadJump.nextUnread(
            projects: [first, second],
            currentProjectID: first.id, currentRoleID: firstBusiness.id))
        try check(next.projectID == first.id && next.roleID == firstDeveloper.id)
        next = try require(UnreadJump.nextUnread(
            projects: [first, second],
            currentProjectID: first.id, currentRoleID: firstDeveloper.id))
        try check(next.projectID == second.id && next.roleID == secondTester.id)
        next = try require(UnreadJump.nextUnread(
            projects: [first, second],
            currentProjectID: second.id, currentRoleID: secondTester.id))
        try check(next.projectID == first.id && next.roleID == firstDeveloper.id)
        // 没选中分支时从头找。
        next = try require(UnreadJump.nextUnread(
            projects: [first, second], currentProjectID: nil, currentRoleID: nil))
        try check(next.roleID == firstDeveloper.id)
        // 归档掉甲开发后只剩乙测试；乙测试也读完就没有下一个了。
        if var role = first.role(firstDeveloper.id) {
            role.archived = true
            first.roles.replaceByID(role)
        }
        next = try require(UnreadJump.nextUnread(
            projects: [first, second],
            currentProjectID: first.id, currentRoleID: firstBusiness.id))
        try check(next.roleID == secondTester.id)
        if var role = second.role(secondTester.id) {
            role.readCount = role.messages.count
            second.roles.replaceByID(role)
        }
        try check(UnreadJump.nextUnread(
            projects: [first, second],
            currentProjectID: first.id, currentRoleID: firstBusiness.id) == nil)
        try check(UnreadJump.nextUnread(
            projects: [], currentProjectID: nil, currentRoleID: nil) == nil)
    }

    func previousUnreadCyclesAcrossProjects() throws {
        // 上一个未读分支：和下一个同一份顺序，从当前分支往前找，
        // 到头绕回末尾；已归档分支和当前分支本身不算，没有未读
        // 时为 nil。快捷键已登记。
        var first = RelayProject(name: "甲", directory: "/tmp")
        var second = RelayProject(name: "乙", directory: "/tmp")
        let firstBusiness = try require(first.business)
        let firstDeveloper = try require(first.roles.first { $0.kind == .developer })
        let secondTester = try require(second.roles.first { $0.kind == .tester })
        addMessage("甲开发的新消息", to: firstDeveloper.id, in: &first)
        addMessage("乙测试的新消息", to: secondTester.id, in: &second)
        // 从乙测试往前：先到甲开发，再绕回乙测试。
        var previous = try require(UnreadJump.previousUnread(
            projects: [first, second],
            currentProjectID: second.id, currentRoleID: secondTester.id))
        try check(previous.projectID == first.id && previous.roleID == firstDeveloper.id)
        previous = try require(UnreadJump.previousUnread(
            projects: [first, second],
            currentProjectID: first.id, currentRoleID: firstDeveloper.id))
        try check(previous.projectID == second.id && previous.roleID == secondTester.id)
        // 从甲主业务往前直接绕到末尾的乙测试；没选中分支时从末尾找。
        previous = try require(UnreadJump.previousUnread(
            projects: [first, second],
            currentProjectID: first.id, currentRoleID: firstBusiness.id))
        try check(previous.roleID == secondTester.id)
        previous = try require(UnreadJump.previousUnread(
            projects: [first, second], currentProjectID: nil, currentRoleID: nil))
        try check(previous.roleID == secondTester.id)
        // 两个未读都清掉就没有上一个了。
        if var role = first.role(firstDeveloper.id) {
            role.readCount = role.messages.count
            first.roles.replaceByID(role)
        }
        if var role = second.role(secondTester.id) {
            role.readCount = role.messages.count
            second.roles.replaceByID(role)
        }
        try check(UnreadJump.previousUnread(
            projects: [first, second],
            currentProjectID: first.id, currentRoleID: firstBusiness.id) == nil)
        try check(KeyboardShortcuts.all.contains { $0.id == "prev-unread" && $0.keys == "⌘⌥⇧U" })
    }

    func selectRoleJumpsToFirstUnread() async throws {
        // 点开有未读的分支：跳转目标和分隔线都记成第一条未读，条数是未读数；
        // 点开没有未读的分支：分隔线清掉，旧的跳转目标也不留。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(developer.id)
        let card = RelayCard(source: developer.id, target: business.id, title: "核对", brief: "核对一下")
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        store.confirmCard(saved.id)
        try await waitForTurns(store)
        let businessMessages = try require(store.project?.role(business.id)?.messages)
        try check(store.project?.role(business.id)?.unreadCount == 2)
        store.selectRole(business.id)
        try check(store.jumpToMessageID == businessMessages[0].id)
        try check(store.unreadDividerID == businessMessages[0].id)
        try check(store.unreadDividerCount == 2)
        store.selectRole(developer.id)
        try check(store.unreadDividerID == nil)
        try check(store.unreadDividerCount == 0)
        try check(store.jumpToMessageID == nil)
    }

    func roleNamingCopyNameIsUnique() throws {
        // 复制分支的名字：默认加“副本”，重名了再往后加数字；空名字先给个“分支”。
        try check(RoleNaming.copyName(for: "开发", existing: []) == "开发 副本")
        try check(RoleNaming.copyName(for: "开发", existing: ["开发 副本"]) == "开发 副本 2")
        try check(RoleNaming.copyName(for: "开发", existing: ["开发 副本", "开发 副本 2"]) == "开发 副本 3")
        try check(RoleNaming.copyName(for: "  ", existing: []) == "分支 副本")
    }

    func duplicateRoleCopiesSettingsAndStartsFresh() throws {
        // 复制分支：提供方、模型、提示词和备注照搬，消息、会话绑定和耗时统计
        // 不带，全新对话；名字自动加“副本”，再复制一次加数字；主业务不复制。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "样本项目", directory: directory.path)
        var developer = try require(store.project?.roles.first { $0.kind == .developer })
        developer.model = "gpt-5"
        developer.instructions = "自定义提示词"
        developer.note = "负责登录"
        // 新建 store 的模型目录是空的，saveRole 改模型时会校验目录里的模型，
        // 先把 gpt-5 登记进去，不然 saveRole 报“当前模型已从模型配置移除”。
        try store.saveNativeModels(["gpt-5"], for: .codex)
        try check(store.saveRole(developer))
        try check(store.duplicateRole(developer.id))
        let copy = try require(store.project?.roles.first { $0.name == "开发 副本" })
        try check(copy.kind == .developer)
        try check(copy.model == "gpt-5")
        try check(copy.instructions == "自定义提示词")
        try check(copy.note == "负责登录")
        try check(copy.messages.isEmpty)
        try check(copy.sessionID == nil)
        try check(copy.readCount == 0)
        try check(copy.archived == false)
        try check(store.duplicateRole(developer.id))
        try check(store.project?.roles.contains { $0.name == "开发 副本 2" } == true)
        let business = try require(store.project?.business)
        try check(store.duplicateRole(business.id) == false)
    }

    func attachmentSizeFormatsBytes() throws {
        // 附件大小文案：1024 以下写 B，1 MB 以下写 KB，1 MB 以上写一位小数 MB。
        try check(AttachmentSize.string(bytes: 0) == "0 B")
        try check(AttachmentSize.string(bytes: 512) == "512 B")
        try check(AttachmentSize.string(bytes: 1023) == "1023 B")
        try check(AttachmentSize.string(bytes: 1024) == "1 KB")
        try check(AttachmentSize.string(bytes: 1536) == "1 KB")
        try check(AttachmentSize.string(bytes: 1048575) == "1023 KB")
        try check(AttachmentSize.string(bytes: 1048576) == "1.0 MB")
        try check(AttachmentSize.string(bytes: 2500000) == "2.4 MB")
    }

    func attachmentPreviewCaptionShowsNameAndSize() throws {
        // 大图预览的标题行：名字加大小，同名文件分得清；旧数据没有大小时
        // 只写名字，不编造。
        try check(AttachmentSize.previewCaption(name: "截图.png", size: 2048) == "截图.png · 2 KB")
        try check(AttachmentSize.previewCaption(name: "截图.png", size: nil) == "截图.png")
        try check(AttachmentSize.previewCaption(name: "流程图.png", size: 2500000) == "流程图.png · 2.4 MB")
    }

    func attachmentSizeDecodesFromOldData() throws {
        // 旧数据没有 size 字段：解码为 nil，不显示、不编造；有 size 时照常读出来。
        let old = "{\"name\":\"a.pdf\",\"isImage\":false}".data(using: .utf8)!
        let restored = try JSONDecoder().decode(RelayAttachment.self, from: old)
        try check(restored.size == nil)
        let sized = "{\"name\":\"a.pdf\",\"isImage\":false,\"size\":2048}".data(using: .utf8)!
        try check(JSONDecoder().decode(RelayAttachment.self, from: sized).size == 2048)
    }

    func attachmentDraftRecordsSize() throws {
        // 建草稿时大小按文件内容记：100 字节的文件就是 100，不用事后去磁盘上量。
        let draft = try AttachmentDraft(name: "a.txt", data: Data(repeating: 0, count: 100))
        try check(draft.attachment.size == 100)
    }

    func conversationSearchMatchesAttachmentFilename() throws {
        // 对话内搜索也搜附件名：只记得文件名、不记得正文写了什么时也能找到；
        // 正文匹配照常工作；附件名不区分大小写；没有附件的消息只搜正文。
        let withPDF = RelayMessage(isUser: true, text: "需求说明",
                                   attachments: [RelayAttachment(name: "登录接口.PDF", isImage: false)])
        let plain = RelayMessage(isUser: false, text: "已核对。")
        let messages = [withPDF, plain]
        let text: (RelayMessage) -> String = { ConversationSearch.searchableText(for: $0, displayText: \.text) }
        try check(ConversationSearch.matches(in: messages, query: "登录接口", text: text).map(\.id) == [withPDF.id])
        try check(ConversationSearch.matches(in: messages, query: "pdf", text: text).map(\.id) == [withPDF.id])
        try check(ConversationSearch.matches(in: messages, query: "已核对", text: text).map(\.id) == [plain.id])
        try check(ConversationSearch.matches(in: messages, query: "不存在", text: text).isEmpty)
    }

    func draftAttachmentSummaryAndNearLimit() throws {
        // 草稿附件总计文案与上限提醒：80% 就提醒，别等到发送时才报 40 MB 的错。
        try check(AttachmentSize.draftSummary(count: 1, totalBytes: 512) == "1 个附件 · 共 512 B / 40.0 MB")
        try check(AttachmentSize.draftSummary(count: 3, totalBytes: 2500000) == "3 个附件 · 共 2.4 MB / 40.0 MB")
        try check(!AttachmentSize.isNearLimit(totalBytes: 0))
        try check(!AttachmentSize.isNearLimit(totalBytes: 32 * 1024 * 1024 - 1))
        try check(AttachmentSize.isNearLimit(totalBytes: 32 * 1024 * 1024))
        try check(AttachmentSize.isNearLimit(totalBytes: 40 * 1024 * 1024))
    }

    func branchAttachmentsSortedAndSummarized() throws {
        // 附件一览排序与总计：按大小是大的在前、没有大小的旧数据按 0 算沉底，
        // 大小相同时保持消息顺序；按名字不区分大小写；总计只算有大小的。
        let small = BranchAttachmentEntry(attachment: RelayAttachment(name: "b.pdf", isImage: false, size: 100),
                                          messageIndex: 0, snippet: "一", isUserMessage: true)
        let big = BranchAttachmentEntry(attachment: RelayAttachment(name: "a.pdf", isImage: false, size: 5 * 1024 * 1024),
                                        messageIndex: 1, snippet: "二", isUserMessage: false)
        let unsized = BranchAttachmentEntry(attachment: RelayAttachment(name: "c.pdf", isImage: false),
                                            messageIndex: 2, snippet: "三", isUserMessage: true)
        let entries = [small, big, unsized]
        try check(BranchAttachments.sorted(entries: entries, by: .messageOrder).map(\.attachment.name)
                  == ["b.pdf", "a.pdf", "c.pdf"])
        try check(BranchAttachments.sorted(entries: entries, by: .size).map(\.attachment.name)
                  == ["a.pdf", "b.pdf", "c.pdf"])
        try check(BranchAttachments.sorted(entries: entries, by: .name).map(\.attachment.name)
                  == ["a.pdf", "b.pdf", "c.pdf"])
        let sameSize = BranchAttachmentEntry(attachment: RelayAttachment(name: "d.pdf", isImage: false, size: 100),
                                             messageIndex: 3, snippet: "四", isUserMessage: true)
        try check(BranchAttachments.sorted(entries: [small, sameSize], by: .size).map(\.attachment.name)
                  == ["b.pdf", "d.pdf"])
        try check(BranchAttachments.summary(entries: entries) == "共 3 个附件 · 合计 5.0 MB")
        try check(BranchAttachments.summary(entries: [unsized]) == "共 1 个附件")
    }

    func branchAttachmentsMarkdownListsShownEntries() throws {
        // 附件一览复制清单：标题、总计和每条的名字、大小、发送者、
        // 多久前、所在消息首行一起写；旧数据没有大小或时间时那一段
        // 不写；空清单只写标题和总计，不编造条目。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let entries = [
            BranchAttachmentEntry(
                attachment: RelayAttachment(name: "登录接口.pdf", isImage: false, size: 2048),
                messageIndex: 0, snippet: "接口文档", isUserMessage: true,
                messageCreated: now.addingTimeInterval(-3 * 86400)),
            BranchAttachmentEntry(
                attachment: RelayAttachment(name: "截图.png", isImage: true),
                messageIndex: 1, snippet: "AI 回复", isUserMessage: false),
        ]
        let markdown = BranchAttachments.markdown(entries: entries, roleName: "开发", now: now)
        try check(markdown.hasPrefix("# 开发 — 附件清单\n"))
        try check(markdown.contains("共 2 个附件 · 合计 2 KB"))
        try check(markdown.contains("- 登录接口.pdf（2 KB · 我发的 · 3天前）— 接口文档"))
        try check(markdown.contains("- 截图.png（AI 发的）— AI 回复"))
        try check(!markdown.contains("截图.png（2 KB"))
        let empty = BranchAttachments.markdown(entries: [], roleName: "开发", now: now)
        try check(empty.contains("共 0 个附件"))
        try check(!empty.contains("- "))
    }

    func branchAttachmentsEntryHasMessageDate() throws {
        // 附件一览行显示消息日期：同名文件发过好几次时，日期比摘要更能
        // 分清是哪一次发的；collect 从消息的 created 拿，不编造。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let sentAt = Date(timeIntervalSince1970: 1_700_000_000)
        addMessageWithAttachment("接口文档", name: "登录接口.pdf", to: business.id, in: &project, created: sentAt)
        let entries = BranchAttachments.collect(from: project.role(business.id)?.messages ?? [])
        try check(entries.count == 1)
        try check(entries.first?.messageCreated == sentAt)
    }

    func attachmentExportUniqueNameDedupes() throws {
        // 附件导出同名去重：第二个起加 " (2)"、" (3)"，后缀留在最后；
        // 没有后缀的直接加序号；名字非法时给“附件”。
        var used: Set<String> = []
        try check(AttachmentExport.uniqueName("报告.pdf", used: &used) == "报告.pdf")
        try check(AttachmentExport.uniqueName("报告.pdf", used: &used) == "报告 (2).pdf")
        try check(AttachmentExport.uniqueName("报告.pdf", used: &used) == "报告 (3).pdf")
        try check(AttachmentExport.uniqueName("截图", used: &used) == "截图")
        try check(AttachmentExport.uniqueName("截图", used: &used) == "截图 (2)")
        try check(AttachmentExport.uniqueName("  ", used: &used) == "附件")
    }

    func attachmentExportPlanSkipsMissingFiles() throws {
        // 附件导出计划：只留磁盘上找得到的，找不到的跳过不报错，
        // 记一个数；同名文件按传入顺序排，加序号不覆盖。
        let folder = try fixture()
        defer { try? FileManager.default.removeItem(at: folder) }
        let real = folder.appending(path: "报告.pdf")
        try Data("内容".utf8).write(to: real)
        let entries = [
            BranchAttachmentEntry(attachment: RelayAttachment(name: "报告.pdf", isImage: false), messageIndex: 0, snippet: "一", isUserMessage: true),
            BranchAttachmentEntry(attachment: RelayAttachment(name: "报告.pdf", isImage: false), messageIndex: 1, snippet: "二", isUserMessage: true),
            BranchAttachmentEntry(attachment: RelayAttachment(name: "没了.pdf", isImage: false), messageIndex: 2, snippet: "三", isUserMessage: true),
        ]
        let plan = AttachmentExport.plan(entries: entries) { attachment in
            folder.appending(path: attachment.name)
        }
        try check(plan.items.map(\.name) == ["报告.pdf", "报告 (2).pdf"])
        try check(plan.items.first?.source == real)
        try check(plan.skipped == 1)
    }

    func attachmentSavePreservesExistingFileOnReadFailure() throws {
        let folder = try fixture()
        defer { try? FileManager.default.removeItem(at: folder) }
        let source = folder.appending(path: "原件.txt")
        let target = folder.appending(path: "副本.txt")
        let original = Data("已有内容".utf8)
        let replacement = Data("新内容".utf8)
        try original.write(to: target)
        try check((try? AttachmentExport.saveCopy(from: source, to: target)) == nil)
        let retained = try Data(contentsOf: target)
        try check(retained == original)
        try replacement.write(to: source)
        try AttachmentExport.saveCopy(from: source, to: target)
        let saved = try Data(contentsOf: target)
        try check(saved == replacement)
        try AttachmentExport.saveCopy(from: source, to: source)
        let unchanged = try Data(contentsOf: source)
        try check(unchanged == replacement)
    }

    func attachmentFolderExpansionExpandsTopLevelFiles() throws {
        // 拖文件夹进输入框：只取顶层文件，子文件夹不递归、隐藏文件跳过，
        // 顺序按文件名排；单个文件原样通过，不存在的文件跳过。单个文件
        // 放在被展开的文件夹外面，不然展开文件夹时它会被数进去两次。
        let folder = try fixture()
        defer { try? FileManager.default.removeItem(at: folder) }
        let b = folder.appending(path: "b.txt")
        let a = folder.appending(path: "a.txt")
        try Data("乙".utf8).write(to: b)
        try Data("甲".utf8).write(to: a)
        let sub = folder.appending(path: "子文件夹")
        try FileManager.default.createDirectory(at: sub, withIntermediateDirectories: true)
        try Data("里".utf8).write(to: sub.appending(path: "里面.txt"))
        try Data("藏".utf8).write(to: folder.appending(path: ".藏起来.txt"))
        let singleFolder = try fixture()
        defer { try? FileManager.default.removeItem(at: singleFolder) }
        let single = singleFolder.appending(path: "单个.pdf")
        try Data("单".utf8).write(to: single)
        let expanded = AttachmentDraft.expandingFolders([folder, single, folder.appending(path: "没了.txt")])
        try check(expanded.map(\.lastPathComponent) == ["a.txt", "b.txt", "单个.pdf"])
        try check(AttachmentDraft.expandingFolders([sub]).map(\.lastPathComponent) == ["里面.txt"])
        try check(AttachmentDraft.expandingFolders([]).isEmpty)
    }

    func globalSearchFindsAttachmentsByFilename() throws {
        // 全局搜索搜附件：只记得文件名、不记得在哪个分支时也能找到；
        // 按分支顺序返回，文件名不区分大小写；已归档的分支不搜；
        // 空查询不返回；跨项目也能搜。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessage("需求说明", to: business.id, in: &project)
        addMessageWithAttachment("接口文档.pdf", name: "登录接口.PDF", to: developer.id, in: &project)
        addMessageWithAttachment("截图", name: "登录页.png", to: business.id, in: &project, isUser: false)
        var hits = GlobalSearch.searchAttachments(in: project, query: "登录")
        // 按分支顺序返回：主业务在开发前面，所以登录页.png 在登录接口.PDF 前面。
        try check(hits.map(\.attachment.name) == ["登录页.png", "登录接口.PDF"])
        try check(hits.map(\.roleID) == [business.id, developer.id])
        try check(hits.map(\.projectName) == ["示例", "示例"])
        try check(hits.first?.isUser == false)
        try check(GlobalSearch.searchAttachments(in: project, query: "PDF").count == 1)
        try check(GlobalSearch.searchAttachments(in: project, query: "").isEmpty)
        try check(GlobalSearch.searchAttachments(in: project, query: "不存在").isEmpty)
        var archivedDeveloper = developer
        archivedDeveloper.archived = true
        project.roles.replaceByID(archivedDeveloper)
        hits = GlobalSearch.searchAttachments(in: project, query: "登录")
        try check(hits.map(\.attachment.name) == ["登录页.png"])
        var other = RelayProject(name: "另一项目", directory: "/tmp/other")
        let otherBusiness = try require(other.business)
        addMessageWithAttachment("补充", name: "登录流程.docx", to: otherBusiness.id, in: &other)
        let cross = GlobalSearch.searchAttachments(in: [project, other], query: "登录")
        try check(cross.map(\.attachment.name) == ["登录页.png", "登录流程.docx"])
        try check(cross.last?.projectName == "另一项目")
    }

    func globalSearchAttachmentHitShowsSnippet() throws {
        // 全局搜索附件结果显示消息摘要：同名文件好几个时，只看名字分不清
        // 是为哪句话发的，看一眼摘要才知道；超长首行截断加省略号，没有
        // 正文的消息写“用户消息”/“AI 回复”。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessageWithAttachment("登录接口文档第一行\n第二行说明", name: "登录接口.PDF", to: developer.id, in: &project)
        addMessageWithAttachment("", name: "空消息.png", to: business.id, in: &project, isUser: false)
        addMessageWithAttachment(String(repeating: "长", count: 50), name: "长说明.txt", to: developer.id, in: &project)
        let hits = GlobalSearch.searchAttachments(in: project, query: "登录")
        try check(hits.first?.snippet == "登录接口文档第一行")
        let empty = GlobalSearch.searchAttachments(in: project, query: "空消息")
        try check(empty.first?.snippet == "AI 回复")
        let long = GlobalSearch.searchAttachments(in: project, query: "长说明")
        try check(long.first?.snippet.count == 41)
        try check(long.first?.snippet.hasSuffix("…") == true)
    }

    func globalSearchSortsNewestFirst() throws {
        // 全局搜索排序：默认按分支顺序；最新优先时按时间倒序，同一时间的
        // 命中保持原来的分支顺序；消息、交接卡、附件三类命中都一样。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let old = Date(timeIntervalSince1970: 1_000)
        let mid = Date(timeIntervalSince1970: 2_000)
        let new = Date(timeIntervalSince1970: 3_000)
        // 主业务旧、开发新：分支顺序和时间顺序正好反过来，才能验出区别。
        addMessage("登录旧", to: business.id, in: &project, created: old)
        addMessage("登录新", to: developer.id, in: &project, isUser: false, created: new)
        addMessage("登录中", to: developer.id, in: &project, isUser: false, created: mid)
        let hits = GlobalSearch.search(in: project, query: "登录")
        try check(hits.map(\.message.text) == ["登录旧", "登录新", "登录中"])
        try check(GlobalSearch.sorted(hits, by: .branchOrder).map(\.message.text)
                  == ["登录旧", "登录新", "登录中"])
        try check(GlobalSearch.sorted(hits, by: .newestFirst).map(\.message.text)
                  == ["登录新", "登录中", "登录旧"])
        // 同一时间：保持原来的分支顺序。
        var tie = RelayProject(name: "同时间", directory: "/tmp")
        let tieBusiness = try require(tie.business)
        let tieDeveloper = try require(tie.roles.first { $0.kind == .developer })
        addMessage("登录甲", to: tieBusiness.id, in: &tie, created: new)
        addMessage("登录乙", to: tieDeveloper.id, in: &tie, isUser: false, created: new)
        let tieHits = GlobalSearch.search(in: tie, query: "登录")
        try check(GlobalSearch.sorted(tieHits, by: .newestFirst).map(\.message.text)
                  == ["登录甲", "登录乙"])
        // 交接卡和附件也按各自的时间排。
        project.cards.append(RelayCard(source: business.id, target: developer.id,
                                       title: "登录旧卡", brief: "登录", created: old))
        project.cards.append(RelayCard(source: business.id, target: developer.id,
                                       title: "登录新卡", brief: "登录", created: new))
        let cardHits = GlobalSearch.searchCards(in: project, query: "登录")
        try check(cardHits.map(\.card.title) == ["登录旧卡", "登录新卡"])
        try check(GlobalSearch.sorted(cardHits, by: .newestFirst).map(\.card.title)
                  == ["登录新卡", "登录旧卡"])
        addMessageWithAttachment("旧附件", name: "登录旧.pdf", to: business.id, in: &project, created: old)
        addMessageWithAttachment("新附件", name: "登录新.pdf", to: developer.id, in: &project,
                                 isUser: false, created: new)
        let attachmentHits = GlobalSearch.searchAttachments(in: project, query: "登录")
        try check(attachmentHits.map(\.attachment.name) == ["登录旧.pdf", "登录新.pdf"])
        try check(GlobalSearch.sorted(attachmentHits, by: .newestFirst).map(\.attachment.name)
                  == ["登录新.pdf", "登录旧.pdf"])
    }

    func globalSearchTimeRangeFiltersHits() throws {
        // 全局搜索按时间范围筛选：今天按自然日算，7 天 / 30 天按 24 小时
        // 回推；范围外的消息、卡片、附件命中去掉，顺序不变；将来的
        // 时间也算在内，别让时钟快几分钟的消息被筛掉。
        let calendar = Calendar.current
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!
        let yesterday = noon.addingTimeInterval(-26 * 3600)
        let eightDaysAgo = noon.addingTimeInterval(-8 * 24 * 3600)
        let fortyDaysAgo = noon.addingTimeInterval(-40 * 24 * 3600)
        let laterToday = noon.addingTimeInterval(3600)
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessage("登录今", to: business.id, in: &project, created: noon)
        addMessage("登录昨", to: business.id, in: &project, created: yesterday)
        addMessage("登录8天前", to: developer.id, in: &project, isUser: false, created: eightDaysAgo)
        addMessage("登录40天前", to: developer.id, in: &project, isUser: false, created: fortyDaysAgo)
        addMessage("登录未来", to: developer.id, in: &project, isUser: false, created: laterToday)
        let hits = GlobalSearch.search(in: project, query: "登录")
        try check(hits.map(\.message.text) == ["登录今", "登录昨", "登录8天前", "登录40天前", "登录未来"])
        try check(GlobalSearch.filtered(hits, range: .today, now: noon).map(\.message.text)
                  == ["登录今", "登录未来"])
        try check(GlobalSearch.filtered(hits, range: .last7Days, now: noon).map(\.message.text)
                  == ["登录今", "登录昨", "登录未来"])
        try check(GlobalSearch.filtered(hits, range: .last30Days, now: noon).map(\.message.text)
                  == ["登录今", "登录昨", "登录8天前", "登录未来"])
        try check(GlobalSearch.filtered(hits, range: .all, now: noon).count == 5)
        // 卡片按创建时间筛，附件按所在消息的时间筛。
        project.cards.append(RelayCard(source: business.id, target: developer.id,
                                       title: "登录今卡", brief: "登录", created: noon))
        project.cards.append(RelayCard(source: business.id, target: developer.id,
                                       title: "登录旧卡", brief: "登录", created: fortyDaysAgo))
        let cardHits = GlobalSearch.searchCards(in: project, query: "登录")
        try check(GlobalSearch.filtered(cardHits, range: .last7Days, now: noon).map(\.card.title)
                  == ["登录今卡"])
        addMessageWithAttachment("登录今附件", name: "登录今.pdf", to: business.id, in: &project, created: noon)
        addMessageWithAttachment("登录8天前附件", name: "登录旧.pdf", to: developer.id, in: &project,
                                 isUser: false, created: eightDaysAgo)
        let attachmentHits = GlobalSearch.searchAttachments(in: project, query: "登录")
        try check(GlobalSearch.filtered(attachmentHits, range: .today, now: noon).map(\.attachment.name)
                  == ["登录今.pdf"])
        try check(GlobalSearch.filtered(attachmentHits, range: .last30Days, now: noon).map(\.attachment.name)
                  == ["登录今.pdf", "登录旧.pdf"])
    }

    func globalSearchFiltersMessagesBySender() throws {
        // 全局搜索按发送者筛消息：只看我的、只看 AI 的、只看交接，
        // 口径和对话按发言人筛选一致，交接消息不混进 AI 回复；
        // 全部时原样返回，顺序不变。
        let roleID = UUID()
        let projectID = UUID()
        func hit(_ message: RelayMessage) -> GlobalSearch.Hit {
            GlobalSearch.Hit(roleID: roleID, roleName: "开发",
                             projectID: projectID, projectName: "示例", message: message)
        }
        let hits = [
            hit(RelayMessage(isUser: true, text: "登录我发的")),
            hit(RelayMessage(isUser: false, text: "登录 AI 回的")),
            hit(RelayMessage(isUser: false, text: "登录交接", handoffCardIDs: [UUID()])),
            hit(RelayMessage(isUser: true, text: "登录我又发的")),
        ]
        try check(GlobalSearch.filtered(hits, speaker: .all).count == 4)
        try check(GlobalSearch.filtered(hits, speaker: .user).map(\.message.text)
                  == ["登录我发的", "登录我又发的"])
        try check(GlobalSearch.filtered(hits, speaker: .assistant).map(\.message.text)
                  == ["登录 AI 回的"])
        try check(GlobalSearch.filtered(hits, speaker: .handoff).map(\.message.text)
                  == ["登录交接"])
        // 发送者偏好跟着筛选偏好一起存：新存的七段读回来还是原样，
        // 旧版本存的六段照读、发送者回退全部消息，坏值只回退那一段。
        let custom = GlobalSearchPreferences(speaker: .assistant)
        try check(GlobalSearchPreferences.decode(custom.encoded) == custom)
        let legacy = GlobalSearchPreferences.decode("newestFirst|cards|last7Days|1|1|1")
        try check(legacy.currentProjectOnly == true)
        try check(legacy.speaker == .all)
        let partial = GlobalSearchPreferences.decode("newestFirst|cards|last7Days|1|1|1|不认识")
        try check(partial.sort == .newestFirst)
        try check(partial.speaker == .all)
    }

    func globalSearchFiltersStarredOnly() throws {
        // 全局搜索只看收藏：搜词时只留当时标过的消息，顺序不变；
        // 关着时原样返回，和发送者筛选叠加时两边都算数。
        let roleID = UUID()
        let projectID = UUID()
        func hit(_ message: RelayMessage) -> GlobalSearch.Hit {
            GlobalSearch.Hit(roleID: roleID, roleName: "开发",
                             projectID: projectID, projectName: "示例", message: message)
        }
        let hits = [
            hit(RelayMessage(isUser: true, text: "登录口径我定的", starred: true)),
            hit(RelayMessage(isUser: false, text: "登录 AI 回的")),
            hit(RelayMessage(isUser: false, text: "登录结论收藏了", starred: true)),
            hit(RelayMessage(isUser: true, text: "登录我又发的")),
        ]
        try check(GlobalSearch.filtered(hits, starredOnly: false).count == 4)
        try check(GlobalSearch.filtered(hits, starredOnly: true).map(\.message.text)
                  == ["登录口径我定的", "登录结论收藏了"])
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, speaker: .assistant), starredOnly: true)
            .map(\.message.text) == ["登录结论收藏了"])
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, speaker: .handoff), starredOnly: true).isEmpty)
        // 只看收藏跟着筛选偏好一起存：新存的八段读回来还是原样，
        // 旧版本存的七段照读、只看收藏回退关着，发送者照旧读得懂。
        let custom = GlobalSearchPreferences(speaker: .assistant, starredOnly: true)
        try check(GlobalSearchPreferences.decode(custom.encoded) == custom)
        let legacy = GlobalSearchPreferences.decode("newestFirst|cards|last7Days|1|1|1|assistant")
        try check(legacy.speaker == .assistant)
        try check(legacy.starredOnly == false)
        let partial = GlobalSearchPreferences.decode("newestFirst|cards|last7Days|1|1|1|assistant|乱写")
        try check(partial.speaker == .assistant)
        try check(partial.starredOnly == false)
    }

    func globalSearchFiltersAttachmentsOnly() throws {
        // 全局搜索只看有附件：记得某句话是跟着截图或文件一起发的
        // 时只留带了附件的消息，顺序不变；附件为空数组的不算带了
        // 附件；关着时原样返回，和发送者、只看收藏叠加时都算数。
        let roleID = UUID()
        let projectID = UUID()
        func hit(_ message: RelayMessage) -> GlobalSearch.Hit {
            GlobalSearch.Hit(roleID: roleID, roleName: "开发",
                             projectID: projectID, projectName: "示例", message: message)
        }
        let hits = [
            hit(RelayMessage(isUser: true, text: "登录截图在这",
                             attachments: [RelayAttachment(name: "登录.png", isImage: true)],
                             starred: true)),
            hit(RelayMessage(isUser: false, text: "登录 AI 回的")),
            hit(RelayMessage(isUser: false, text: "登录报告在这",
                             attachments: [RelayAttachment(name: "登录.pdf", isImage: false)])),
            hit(RelayMessage(isUser: true, text: "登录我又发的", attachments: [])),
        ]
        try check(GlobalSearch.filtered(hits, attachmentsOnly: false).count == 4)
        try check(GlobalSearch.filtered(hits, attachmentsOnly: true).map(\.message.text)
                  == ["登录截图在这", "登录报告在这"])
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, speaker: .assistant), attachmentsOnly: true)
            .map(\.message.text) == ["登录报告在这"])
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, starredOnly: true), attachmentsOnly: true)
            .map(\.message.text) == ["登录截图在这"])
        // 只看有附件跟着筛选偏好一起存：新存的九段读回来还是
        // 原样，旧版本存的八段照读、只看有附件回退关着，只看
        // 收藏照旧读得懂。
        let custom = GlobalSearchPreferences(starredOnly: true, attachmentsOnly: true)
        try check(GlobalSearchPreferences.decode(custom.encoded) == custom)
        let legacy = GlobalSearchPreferences.decode("newestFirst|cards|last7Days|1|1|1|assistant|1")
        try check(legacy.starredOnly == true)
        try check(legacy.attachmentsOnly == false)
        let partial = GlobalSearchPreferences.decode("newestFirst|cards|last7Days|1|1|1|assistant|1|乱写")
        try check(partial.starredOnly == true)
        try check(partial.attachmentsOnly == false)
    }

    func globalSearchFiltersCancelledOnly() throws {
        // 全局搜索只看已中止：一轮跑到一半被停掉、回复只流
        // 出一半，搜词时只留当时中止的那几条，顺序不变；关
        // 着时原样返回，和只看有附件、只看收藏叠加时都算数。
        let roleID = UUID()
        let projectID = UUID()
        func hit(_ message: RelayMessage) -> GlobalSearch.Hit {
            GlobalSearch.Hit(roleID: roleID, roleName: "开发",
                             projectID: projectID, projectName: "示例", message: message)
        }
        let hits = [
            hit(RelayMessage(isUser: true, text: "登录问题在这")),
            hit(RelayMessage(isUser: false, text: "登录答到一半",
                             attachments: [RelayAttachment(name: "登录.png", isImage: true)],
                             starred: true, cancelled: true)),
            hit(RelayMessage(isUser: false, text: "登录答完了")),
            hit(RelayMessage(isUser: false, text: "登录又停了", cancelled: true)),
        ]
        try check(GlobalSearch.filtered(hits, cancelledOnly: false).count == 4)
        try check(GlobalSearch.filtered(hits, cancelledOnly: true).map(\.message.text)
                  == ["登录答到一半", "登录又停了"])
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, attachmentsOnly: true), cancelledOnly: true)
            .map(\.message.text) == ["登录答到一半"])
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, starredOnly: true), cancelledOnly: true)
            .map(\.message.text) == ["登录答到一半"])
    }

    func globalSearchFiltersAttachmentsByKind() throws {
        // 全局搜索附件按类型筛：同名附件里截图和日志文件混在
        // 一起时只看图片或只看文件，顺序不变；全部附件时原样
        // 全留，和时间范围叠加时都算数。
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        func hit(_ name: String, isImage: Bool, daysAgo: Double) -> GlobalSearch.AttachmentHit {
            GlobalSearch.AttachmentHit(
                attachment: RelayAttachment(name: name, isImage: isImage),
                messageID: UUID(),
                messageCreated: now.addingTimeInterval(-daysAgo * 86400),
                isUser: true, roleID: UUID(), roleName: "开发",
                projectID: UUID(), projectName: "示例")
        }
        let hits = [
            hit("登录页.png", isImage: true, daysAgo: 0),
            hit("登录日志.txt", isImage: false, daysAgo: 0),
            hit("登录旧图.png", isImage: true, daysAgo: 10),
            hit("登录报告.pdf", isImage: false, daysAgo: 10),
        ]
        try check(GlobalSearch.filtered(hits, attachmentKind: .all).count == 4)
        try check(GlobalSearch.filtered(hits, attachmentKind: .images)
            .map(\.attachment.name) == ["登录页.png", "登录旧图.png"])
        try check(GlobalSearch.filtered(hits, attachmentKind: .files)
            .map(\.attachment.name) == ["登录日志.txt", "登录报告.pdf"])
        // 和时间范围叠加：最近 7 天里只看图片，只剩今天那张。
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, range: .last7Days, now: now),
            attachmentKind: .images).map(\.attachment.name) == ["登录页.png"])
        try check(GlobalSearch.AttachmentKind.allCases.map(\.title)
                  == ["全部附件", "只看图片", "只看文件"])
    }

    func globalSearchFiltersMessagesByModel() throws {
        // 全局搜索按模型筛：只留那个模型答的消息，用户消息和
        // 没记模型的老回复不算任何模型、筛了模型就不出现；
        // 不传模型时原样全留，和发送者、只看收藏叠加时都
        // 算数，选了没有消息的模型结果为空不报错。
        let roleID = UUID()
        let projectID = UUID()
        func hit(_ message: RelayMessage) -> GlobalSearch.Hit {
            GlobalSearch.Hit(roleID: roleID, roleName: "开发",
                             projectID: projectID, projectName: "示例", message: message)
        }
        let hits = [
            hit(RelayMessage(isUser: false, text: "登录甲模型方案", starred: true,
                             model: "model-a")),
            hit(RelayMessage(isUser: false, text: "登录乙模型方案", model: "model-b")),
            hit(RelayMessage(isUser: false, text: "登录没记模型的老回复")),
            hit(RelayMessage(isUser: true, text: "登录我定的口径")),
        ]
        try check(GlobalSearch.filtered(hits, model: nil).count == 4)
        try check(GlobalSearch.filtered(hits, model: "model-a").map(\.message.text)
                  == ["登录甲模型方案"])
        try check(GlobalSearch.filtered(hits, model: "model-b").map(\.message.text)
                  == ["登录乙模型方案"])
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, speaker: .user), model: "model-a").isEmpty)
        try check(GlobalSearch.filtered(
            GlobalSearch.filtered(hits, starredOnly: true), model: "model-a")
            .map(\.message.text) == ["登录甲模型方案"])
        try check(GlobalSearch.filtered(hits, model: "不存在的模型").isEmpty)
    }

    func globalSearchFiltersCardsNotedOnly() throws {
        // 全局搜索卡片只看有备注：同句话在没备注的卡上也出现
        // 过时，只留当时留过话的那几张，备注只有空白的不算；
        // 关着时原样全留，顺序不变。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "登录等接口",
                      brief: "登录", note: "等接口定稿再确认"),
            RelayCard(source: business.id, target: developer.id, title: "登录没备注",
                      brief: "登录"),
            RelayCard(source: business.id, target: developer.id, title: "登录空白备注",
                      brief: "登录", note: "   "),
            RelayCard(source: developer.id, target: business.id, title: "登录已催",
                      brief: "登录", status: .sent, note: "已催过一次"),
        ]
        let hits = GlobalSearch.searchCards(in: project, query: "登录")
        try check(hits.map(\.card.title)
                  == ["登录等接口", "登录没备注", "登录空白备注", "登录已催"])
        try check(GlobalSearch.filtered(hits, notedOnly: false).count == 4)
        try check(GlobalSearch.filtered(hits, notedOnly: true).map(\.card.title)
                  == ["登录等接口", "登录已催"])
        // 搜备注里的词也一样：命中本来就靠备注，只看有备注不筛掉它。
        let byNote = GlobalSearch.searchCards(in: project, query: "接口定稿")
        try check(GlobalSearch.filtered(byNote, notedOnly: true).map(\.card.title)
                  == ["登录等接口"])
    }

    func globalSearchFiltersCardsAttachmentsOnly() throws {
        // 全局搜索卡片只看有附件：同句话在没带附件的卡上也
        // 出现过时，只留带了附件的那几张，附件为空数组的
        // 不算；关着时原样全留，和只看有备注叠加。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "登录带截图",
                      brief: "登录",
                      attachments: [RelayAttachment(name: "登录页.png", isImage: true)],
                      note: "对着截图改"),
            RelayCard(source: business.id, target: developer.id, title: "登录没附件",
                      brief: "登录"),
            RelayCard(source: business.id, target: developer.id, title: "登录空附件",
                      brief: "登录", attachments: []),
            RelayCard(source: developer.id, target: business.id, title: "登录带日志",
                      brief: "登录", status: .sent,
                      attachments: [RelayAttachment(name: "日志.txt", isImage: false)]),
        ]
        let hits = GlobalSearch.searchCards(in: project, query: "登录")
        try check(hits.map(\.card.title)
                  == ["登录带截图", "登录没附件", "登录空附件", "登录带日志"])
        try check(GlobalSearch.filtered(hits, attachmentsOnly: false).count == 4)
        try check(GlobalSearch.filtered(hits, attachmentsOnly: true).map(\.card.title)
                  == ["登录带截图", "登录带日志"])
        // 和只看有备注叠加：带附件又留过话的只剩带截图那张。
        let both = GlobalSearch.filtered(
            GlobalSearch.filtered(hits, notedOnly: true), attachmentsOnly: true)
        try check(both.map(\.card.title) == ["登录带截图"])
    }

    func globalSearchFiltersCardsUncheckedAcceptanceOnly() throws {
        // 全局搜索卡片只看验收未完成：同句话在验收全勾完的
        // 卡上也出现过时，只留验收还没勾完的那几张，没写
        // 验收的不算；关着时原样全留，和只看有附件叠加。
        var project = RelayProject(name: "示例", directory: "/tmp")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        project.cards = [
            RelayCard(source: business.id, target: developer.id, title: "登录勾一半",
                      brief: "登录", acceptance: "- 能登录\n- 能退出",
                      attachments: [RelayAttachment(name: "登录页.png", isImage: true)],
                      checkedAcceptance: [0]),
            RelayCard(source: business.id, target: developer.id, title: "登录全勾完",
                      brief: "登录", acceptance: "- 能登录",
                      checkedAcceptance: [0]),
            RelayCard(source: business.id, target: developer.id, title: "登录没验收",
                      brief: "登录"),
            RelayCard(source: developer.id, target: business.id, title: "登录没勾",
                      brief: "登录", acceptance: "- 能登录", status: .sent),
        ]
        let hits = GlobalSearch.searchCards(in: project, query: "登录")
        try check(hits.map(\.card.title)
                  == ["登录勾一半", "登录全勾完", "登录没验收", "登录没勾"])
        try check(GlobalSearch.filtered(hits, uncheckedAcceptanceOnly: false).count == 4)
        try check(GlobalSearch.filtered(hits, uncheckedAcceptanceOnly: true)
            .map(\.card.title) == ["登录勾一半", "登录没勾"])
        // 和只看有附件叠加：验收未完又带附件的只剩勾一半那张。
        let both = GlobalSearch.filtered(
            GlobalSearch.filtered(hits, attachmentsOnly: true),
            uncheckedAcceptanceOnly: true)
        try check(both.map(\.card.title) == ["登录勾一半"])
    }

    func globalSearchHasActiveFilterDetectsNonDefaults() throws {
        // 全局搜索一键清除筛选：全是默认时不给入口，任一处
        // 动过默认就算有筛选；查询词不算在这里，它有自己的
        // 清空按钮，清除筛选也不动它。
        try check(GlobalSearch.hasActiveFilter() == false)
        try check(GlobalSearch.hasActiveFilter(sort: .newestFirst))
        try check(GlobalSearch.hasActiveFilter(kind: .cards))
        try check(GlobalSearch.hasActiveFilter(timeRange: .last30Days))
        try check(GlobalSearch.hasActiveFilter(
            options: GlobalSearch.Options(caseSensitive: true)))
        try check(GlobalSearch.hasActiveFilter(
            options: GlobalSearch.Options(wholeWord: true)))
        try check(GlobalSearch.hasActiveFilter(currentProjectOnly: true))
        try check(GlobalSearch.hasActiveFilter(speaker: .assistant))
        try check(GlobalSearch.hasActiveFilter(starredOnly: true))
        try check(GlobalSearch.hasActiveFilter(attachmentsOnly: true))
        try check(GlobalSearch.hasActiveFilter(model: "gpt-5"))
        try check(GlobalSearch.hasActiveFilter(cardNotedOnly: true))
        try check(GlobalSearch.hasActiveFilter(cardAttachmentsOnly: true))
        try check(GlobalSearch.hasActiveFilter(cardUncheckedAcceptanceOnly: true))
        try check(GlobalSearch.hasActiveFilter(cancelledOnly: true))
        try check(GlobalSearch.hasActiveFilter(attachmentKind: .images))
    }

    func globalSearchMarkdownExportsShownResults() throws {
        // 全局搜索结果导出：按面板分区顺序写分支、交接卡、消息、附件，
        // 空的分区不写；消息写命中处摘要，卡带路由和状态，附件带大小。
        let projectID = UUID()
        let roleID = UUID()
        let roles = [GlobalSearch.RoleHit(roleID: roleID, roleName: "开发", model: "gpt-5",
                                          note: "负责登录和支付", projectID: projectID,
                                          projectName: "示例")]
        let cards = [GlobalSearch.CardHit(
            card: RelayCard(source: UUID(), target: roleID, title: "登录卡", brief: "做登录表单"),
            targetID: roleID, targetName: "开发", sourceName: "主业务",
            projectID: projectID, projectName: "示例")]
        let messages = [GlobalSearch.Hit(
            roleID: roleID, roleName: "开发", projectID: projectID, projectName: "示例",
            message: RelayMessage(isUser: false, text: "登录已经做完了，回归也跑过。"))]
        let attachments = [GlobalSearch.AttachmentHit(
            attachment: RelayAttachment(name: "登录流程.png", isImage: true, size: 2048),
            messageID: UUID(), messageCreated: Date(), isUser: true,
            roleID: roleID, roleName: "开发", projectID: projectID, projectName: "示例",
            snippet: "登录流程图")]
        let text = GlobalSearch.markdown(query: "登录", roles: roles, cards: cards,
                                         messages: messages, attachments: attachments)
        try check(text.hasPrefix("# 全局搜索「登录」"))
        try check(text.contains("共 1 条消息 · 1 张卡 · 1 个附件 · 1 个分支"))
        try check(text.contains("## 分支 · 1 个"))
        try check(text.contains("**开发**（示例）· gpt-5"))
        try check(text.contains("负责登录和支付"))
        try check(text.contains("## 交接卡 · 1 张"))
        try check(text.contains("**登录卡**（示例）· 主业务 → 开发 · 待确认"))
        try check(text.contains("做登录表单"))
        try check(text.contains("## 消息 · 1 条"))
        try check(text.contains("**AI 回复**（示例 · 开发）"))
        try check(text.contains("登录已经做完了"))
        try check(text.contains("## 附件 · 1 个"))
        try check(text.contains("**登录流程.png**（示例 · 开发）· 2 KB"))
        try check(text.contains("登录流程图"))
        // 分区顺序和面板一致：分支在卡片前，卡片在消息前，消息在附件前。
        let branchRange = try require(text.range(of: "## 分支"))
        let cardRange = try require(text.range(of: "## 交接卡"))
        let messageRange = try require(text.range(of: "## 消息"))
        let attachmentRange = try require(text.range(of: "## 附件"))
        try check(branchRange.lowerBound < cardRange.lowerBound)
        try check(cardRange.lowerBound < messageRange.lowerBound)
        try check(messageRange.lowerBound < attachmentRange.lowerBound)
        // 只有消息命中时，其余分区不写。
        let onlyMessages = GlobalSearch.markdown(query: "登录", roles: [], cards: [],
                                                 messages: messages, attachments: [])
        try check(onlyMessages.contains("## 消息 · 1 条"))
        try check(!onlyMessages.contains("## 分支"))
        try check(!onlyMessages.contains("## 交接卡"))
        try check(!onlyMessages.contains("## 附件"))
    }

    func appearancePreferenceMapsAndPersists() throws {
        // 外观切换：跟随系统时 preferredColorScheme 传 nil，浅色/深色
        // 各传各的；偏好存在 UserDefaults，重启后还在；存了不认识的
        // 值时回退到跟随系统，不让坏偏好把界面锁死。
        try check(AppearancePreference.system.colorScheme == nil)
        try check(AppearancePreference.light.colorScheme == .light)
        try check(AppearancePreference.dark.colorScheme == .dark)
        try check(AppearancePreference.system.title == "跟随系统")
        let previous = UserDefaults.standard.object(forKey: AppearancePreference.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: AppearancePreference.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: AppearancePreference.defaultsKey)
            }
        }
        AppearancePreference.save(.dark)
        try check(AppearancePreference.load() == .dark)
        AppearancePreference.save(.light)
        try check(AppearancePreference.load() == .light)
        UserDefaults.standard.set("sepia", forKey: AppearancePreference.defaultsKey)
        try check(AppearancePreference.load() == .system)
        UserDefaults.standard.removeObject(forKey: AppearancePreference.defaultsKey)
        try check(AppearancePreference.load() == .system)
    }

    func sidebarWidthClampsAndPersists() throws {
        // 侧边栏宽度：夹在 180 到 320 之间，太窄分支名全被截断，太宽
        // 对话区没地方；宽度存在 UserDefaults，重启后还在，存超了
        // 范围的值读回来也夹回去，没存过时是默认的 224。
        try check(SidebarWidth.clamped(100) == 180)
        try check(SidebarWidth.clamped(224) == 224)
        try check(SidebarWidth.clamped(500) == 320)
        let previous = UserDefaults.standard.object(forKey: SidebarWidth.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: SidebarWidth.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: SidebarWidth.defaultsKey)
            }
        }
        SidebarWidth.save(260)
        try check(SidebarWidth.load() == 260)
        SidebarWidth.save(999)
        try check(SidebarWidth.load() == 320)
        SidebarWidth.save(10)
        try check(SidebarWidth.load() == 180)
        UserDefaults.standard.removeObject(forKey: SidebarWidth.defaultsKey)
        try check(SidebarWidth.load() == 224)
    }

    func handoffPaneWidthClampsAndPersists() throws {
        // 交接面板宽度：夹在 240 到 460 之间，太窄卡片标题和口令首行
        // 全被截断，太宽对话区没地方；宽度存在 UserDefaults，重启后
        // 还在，存超了范围的值读回来也夹回去，没存过时是默认的 302，
        // 和以前写死的宽度一致，老用户打开不会突然变样。
        try check(HandoffPaneWidth.clamped(100) == 240)
        try check(HandoffPaneWidth.clamped(302) == 302)
        try check(HandoffPaneWidth.clamped(600) == 460)
        let previous = UserDefaults.standard.object(forKey: HandoffPaneWidth.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: HandoffPaneWidth.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: HandoffPaneWidth.defaultsKey)
            }
        }
        HandoffPaneWidth.save(380)
        try check(HandoffPaneWidth.load() == 380)
        HandoffPaneWidth.save(999)
        try check(HandoffPaneWidth.load() == 460)
        HandoffPaneWidth.save(10)
        try check(HandoffPaneWidth.load() == 240)
        UserDefaults.standard.removeObject(forKey: HandoffPaneWidth.defaultsKey)
        try check(HandoffPaneWidth.load() == 302)
    }

    func conversationExportProjectMarkdown() throws {
        // 导出整个项目：项目名、工作目录打头，全部支按分支分节；
        // 用户消息去掉 “[DevRelay 角色]” 前缀只留真正请求，AI 回复
        // 去掉交接块；交接卡跟在各自的分支后面；已归档的分支标出来。
        var project = RelayProject(name: "示例项目", directory: "/tmp/示例")
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        addMessage("[DevRelay 角色]\n开发\n[本轮请求]\n真正请求是登录", to: business.id, in: &project)
        addMessageWithAttachment("已核对。", name: "截图.png", to: developer.id, in: &project, isUser: false)
        project.cards.append(RelayCard(source: business.id, target: developer.id,
                                       title: "落地登录", brief: "实现登录表单"))
        // 归档前先取当前角色：developer 是加消息之前取的旧快照，直接
        // replaceByID 会把刚加的消息一起盖掉。
        var archivedDeveloper = try require(project.role(developer.id))
        archivedDeveloper.archived = true
        project.roles.replaceByID(archivedDeveloper)
        let text = ConversationExport.projectMarkdown(project: project)
        try check(text.contains("# 示例项目"))
        try check(text.contains("工作目录：/tmp/示例"))
        try check(text.contains("## 主业务"))
        try check(text.contains("## 开发（已归档）"))
        try check(text.contains("真正请求是登录"))
        try check(!text.contains("[DevRelay 角色]"))
        try check(text.contains("已核对。"))
        try check(text.contains("附件：截图.png"))
        try check(text.contains("落地登录"))
    }

    private func addMessage(_ text: String, to roleID: UUID,
                            in project: inout RelayProject, isUser: Bool = true,
                            created: Date = Date(), model: String? = nil,
                            cancelled: Bool = false) {
        guard var role = project.role(roleID) else { return }
        role.messages.append(RelayMessage(isUser: isUser, text: text, created: created,
                                          model: model, cancelled: cancelled))
        project.roles.replaceByID(role)
    }

    private func addMessageWithAttachment(_ text: String, name: String, to roleID: UUID,
                                          in project: inout RelayProject, isUser: Bool = true,
                                          created: Date = Date()) {
        guard var role = project.role(roleID) else { return }
        role.messages.append(RelayMessage(isUser: isUser, text: text,
                                          attachments: [RelayAttachment(name: name, isImage: name.hasSuffix(".png"))],
                                          created: created))
        project.roles.replaceByID(role)
    }

    func conversationExportHTMLStructuresPage() throws {
        // 对话导出 HTML：整页结构齐全，插进来的文本都转义过，收藏、附件、
        // 思路与交接卡都在里面；尖括号原文不直接拼进页面。
        let role = RelayRole(kind: .business)
        let messages = [
            RelayMessage(isUser: true, text: "核对 <退款> 规则"),
            RelayMessage(isUser: false, text: "已核对。", activity: ["查了订单"]),
        ]
        var starred = RelayMessage(isUser: false, text: "重点结论")
        starred.starred = true
        let card = RelayCard(source: role.id, target: role.id, title: "核对", brief: "核对一下")
        let html = ConversationExport.html(projectName: "示例", role: role,
                                           messages: messages + [starred],
                                           displayText: { $0.text },
                                           cards: [card], roleName: { _ in "主业务" })
        try check(html.hasPrefix("<!DOCTYPE html>"))
        try check(html.contains("<title>示例 — 主业务</title>"))
        try check(html.contains("&lt;退款&gt;"))
        try check(!html.contains("<退款>"))
        try check(html.contains("已收藏"))
        try check(html.contains("思路与工具调用"))
        try check(html.contains("交接卡"))
        try check(html.contains("核对"))
        try check(ConversationExport.escaping("a & \"b\" <c>") == "a &amp; &quot;b&quot; &lt;c&gt;")
    }

    func cardNoteDecodesFromOldDataAndSaves() throws {
        // 卡片备注：旧数据没有 note 字段解出来是空串；saveCard 存备注并去掉
        // 首尾空白；复制整张卡时备注一起带走。
        let json = """
        {"id":"6F2B1C3A-0000-4000-8000-000000000004","source":"6F2B1C3A-0000-4000-8000-000000000001","target":"6F2B1C3A-0000-4000-8000-000000000002","title":"核对","brief":"核对一下"}
        """
        let decoded = try JSONDecoder().decode(RelayCard.self, from: Data(json.utf8))
        try check(decoded.note.isEmpty)
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        store.addProject(name: "示例", directory: directory.path)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        var card = RelayCard(source: developer.id, target: business.id, title: "核对", brief: "核对一下")
        card.note = "  等周五再确认  "
        store.saveCard(card)
        let saved = try require(store.project?.cards.first)
        try check(saved.note == "等周五再确认")
        try check(CardExport.cardMarkdown(card: saved, sourceName: "开发", targetName: "主业务")
            .contains("- 备注：等周五再确认"))
        var edited = saved
        edited.note = "改主意了，直接确认"
        store.saveCard(edited)
        try check(store.project?.cards.first?.note == "改主意了，直接确认")
    }

    func scrollShortcutsAreListed() throws {
        // 跳到对话顶部 / 底部的快捷键登记在快捷键一览里，查得到才等于有。
        let shortcuts = KeyboardShortcuts.all
        try check(shortcuts.contains { $0.id == "scroll-top" && $0.keys == "⌘↑" })
        try check(shortcuts.contains { $0.id == "scroll-bottom" && $0.keys == "⌘↓" })
    }

    func attachmentsShortcutIsListed() throws {
        // 附件一览的 ⌘⇧A 登记在快捷键一览里，查得到才等于有；
        // 敲“附件”也能搜到这一条。
        let shortcuts = KeyboardShortcuts.all
        try check(shortcuts.contains { $0.id == "attachments" && $0.keys == "⌘⇧A" })
        try check(KeyboardShortcuts.filter(query: "附件").map(\.id) == ["attachments", "next-attachment", "prev-attachment", "add-attachment", "clear-draft-attachments", "copy-role-attachments", "export-role-attachments", "copy-project-attachments", "export-project-attachments", "next-attachment-role", "prev-attachment-role", "copy-all-attachments", "export-all-attachments", "copy-all-attachment-pending", "export-all-attachment-pending", "copy-project-attachment-pending", "export-project-attachment-pending", "copy-role-attachment-pending", "export-role-attachment-pending", "review-next-attachment-card", "review-project-next-attachment-card", "next-attachment-pending-role", "prev-attachment-pending-role"])
    }

    func findShortcutsAreListed() throws {
        // ⌘G / ⇧⌘G 查找下一个/上一个匹配登记在快捷键一览里，查得到才等于有。
        let shortcuts = KeyboardShortcuts.all
        try check(shortcuts.contains { $0.id == "find-next" && $0.keys == "⌘G" })
        try check(shortcuts.contains { $0.id == "find-previous" && $0.keys == "⇧⌘G" })
    }

    func roleConfigTextSummarizesSettings() throws {
        // 分支配置文本：角色、提供方、模型、备注、提示词都在里面；模型为空
        // 写“（默认）”，备注和提示词为空时不写那几行。
        var role = RelayRole(kind: .developer)
        role.model = "gpt-5"
        role.note = "负责登录"
        role.instructions = "自定义提示词"
        let text = RoleConfigText.summary(for: role)
        try check(text.contains("分支：开发"))
        try check(text.contains("角色：开发"))
        try check(text.contains("提供方：Codex"))
        try check(text.contains("模型：gpt-5"))
        try check(text.contains("备注：负责登录"))
        try check(text.contains("提示词："))
        try check(text.contains("自定义提示词"))
        var bare = RelayRole(kind: .tester)
        bare.instructions = ""
        let plain = RoleConfigText.summary(for: bare)
        try check(plain.contains("模型：（默认）"))
        try check(!plain.contains("备注："))
        try check(!plain.contains("提示词："))
    }

    func roleConfigTextFilenameSanitizesName() throws {
        // 导出配置的文件名：/ \ : 进不了文件名，换成 -；空名字给个“分支”。
        var role = RelayRole(kind: .developer)
        role.name = "开发/登录:测试"
        try check(RoleConfigText.filename(for: role) == "开发-登录-测试-分支配置.txt")
        role.name = "开发\\登录"
        try check(RoleConfigText.filename(for: role) == "开发-登录-分支配置.txt")
        role.name = "  "
        try check(RoleConfigText.filename(for: role) == "分支-分支配置.txt")
        role.name = "开发"
        try check(RoleConfigText.filename(for: role) == "开发-分支配置.txt")
    }

    func roleOverviewSummaryCounts() throws {
        // 分支设置里的对话概览一行：消息、附件、收藏数写清；
        // 没有收藏时不写多余的一段，空分支也照样给一行。
        var role = RelayRole(kind: .developer)
        try check(RoleOverview.summary(for: role) == "0 条消息 · 0 个附件")
        role.messages.append(RelayMessage(isUser: true, text: "看截图",
                                          attachments: [RelayAttachment(name: "登录页.png", isImage: true)]))
        role.messages.append(RelayMessage(isUser: false, text: "已核对。", starred: true))
        try check(RoleOverview.summary(for: role) == "2 条消息 · 1 个附件 · 1 条收藏")
    }

    func connectionTestBuildsPingRequestAndParsesReply() throws {
        // 连接测试：请求是只有 "ping" 的非流式请求，max_tokens=1；回执要
        // 模型名和正文都有才算通，缺一个、空 choices、坏 JSON 都算没测通。
        let body = try ConnectionTest.requestBody(model: "test-model")
        let decoded = try require(try? JSONSerialization.jsonObject(with: body) as? [String: Any])
        try check(decoded["model"] as? String == "test-model")
        try check(decoded["stream"] as? Bool == false)
        try check(decoded["max_tokens"] as? Int == 1)
        let messages = try require(decoded["messages"] as? [[String: Any]])
        try check(messages.first?["content"] as? String == "ping")
        let sample = Data("{\"model\":\"test-model\",\"choices\":[{\"message\":{\"content\":\"pong\"}}]}".utf8)
        let parsed = try require(ConnectionTest.parse(data: sample))
        try check(parsed.model == "test-model")
        try check(parsed.reply == "pong")
        let empty = Data("{\"model\":\"test-model\",\"choices\":[]}".utf8)
        try check(ConnectionTest.parse(data: empty) == nil)
        try check(ConnectionTest.parse(data: Data("not json".utf8)) == nil)
    }

    func connectionTestSummaryFormatsLatency() throws {
        // 测试结果文案：模型名和用时都在一行里，1.26 秒写成 1.3 秒。
        let result = ConnectionTest.Result(model: "test-model", reply: "pong", latency: 1.26)
        try check(ConnectionTest.summary(result) == "连接正常 · 模型 test-model · 用时 1.3 秒")
        try check(ConnectionTest.latencyString(0.04) == "0.0 秒")
    }

    func deleteConnectionBlocksWhenInUseAndRemovesWhenFree() throws {
        // 删除 API 接入：还有分支在用时拦住并写明是哪个分支，换掉模型后才能删；
        // 删完目录里就没有这个接入了。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        let connection = ModelConnection(name: "团队网关", endpoint: "https://example.com/v1",
                                         manualModels: ["test-model"], enabledModels: ["test-model"])
        try store.saveConnection(connection, key: "")
        store.addProject(name: "样本项目", directory: directory.path)
        var developer = try require(store.project?.roles.first { $0.kind == .developer })
        developer.provider = .compatible
        developer.modelConnectionID = connection.id
        developer.model = "test-model"
        try check(store.saveRole(developer))
        do {
            try store.deleteConnection(connection.id)
            try check(false)
        } catch {
            try check(error.localizedDescription.contains("开发"))
        }
        try check(store.modelCatalog.connection(connection.id) != nil)
        try store.saveNativeModels(["gpt-5"], for: .codex)
        developer.provider = .codex
        developer.model = "gpt-5"
        try check(store.saveRole(developer))
        try store.deleteConnection(connection.id)
        try check(store.modelCatalog.connection(connection.id) == nil)
    }

    func handoffPaneTogglePersistsInUserDefaults() throws {
        // 交接面板显隐：默认显示，toggle 后写进 UserDefaults，重启后读回来还是藏着。
        defer { UserDefaults.standard.removeObject(forKey: HandoffPaneVisibility.defaultsKey) }
        UserDefaults.standard.removeObject(forKey: HandoffPaneVisibility.defaultsKey)
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        try check(store.showHandoffPane == true)
        store.toggleHandoffPane()
        try check(store.showHandoffPane == false)
        try check(HandoffPaneVisibility.load() == false)
        let reopened = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        try check(reopened.showHandoffPane == false)
    }

    func sidebarTogglePersistsInUserDefaults() throws {
        // 侧边栏显隐：和交接面板同一套做法，默认显示，toggle 后写进
        // UserDefaults，重启后读回来还是藏着。
        defer { UserDefaults.standard.removeObject(forKey: SidebarVisibility.defaultsKey) }
        UserDefaults.standard.removeObject(forKey: SidebarVisibility.defaultsKey)
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        try check(store.showSidebar == true)
        store.toggleSidebar()
        try check(store.showSidebar == false)
        try check(SidebarVisibility.load() == false)
        let reopened = RelayStore(dataURL: storage) { _, _, _, _, _ in AgentReply(text: "已核对。") }
        try check(reopened.showSidebar == false)
    }

    func turnNotificationFindsFinishedRoles() throws {
        // 系统通知只发给刚跑完的分支：新记录里多出来的键才算，旧记录被新一轮
        // 开始清掉时不算，顺序按分支 id 排。
        let a = UUID(), b = UUID()
        let sorted = [a, b].sorted { $0.uuidString < $1.uuidString }
        try check(TurnNotification.finishedIDs(old: [UUID: TimeInterval](), new: [a: 3, b: 5]) == sorted)
        try check(TurnNotification.finishedIDs(old: [a: 3], new: [a: 3, b: 5]) == [b])
        try check(TurnNotification.finishedIDs(old: [a: 3, b: 5], new: [a: 3]) == [])
        try check(TurnNotification.finishedIDs(old: [a: 3], new: [a: 3]) == [])
    }

    func turnNotificationTargetRoundTripsThroughPendingTarget() throws {
        // 点通知跳到跑完的分支：userInfo 里带项目和分支 id，缺字段或不是
        // UUID 时不跳；目标写进 UserDefaults 再取走，取完清掉，下次打开
        // 应用不再重复跳。
        let projectID = UUID(), roleID = UUID()
        let userInfo: [AnyHashable: Any] = ["projectID": projectID.uuidString,
                                            "roleID": roleID.uuidString]
        let target = try require(TurnNotification.target(from: userInfo))
        try check(target.projectID == projectID)
        try check(target.roleID == roleID)
        try check(TurnNotification.target(from: ["projectID": projectID.uuidString]) == nil)
        try check(TurnNotification.target(from: ["projectID": "不是 UUID", "roleID": roleID.uuidString]) == nil)
        try check(TurnNotification.target(from: [:]) == nil)
        defer { UserDefaults.standard.removeObject(forKey: TurnNotification.pendingTargetKey) }
        UserDefaults.standard.removeObject(forKey: TurnNotification.pendingTargetKey)
        TurnNotification.savePendingTarget(projectID: projectID, roleID: roleID)
        let taken = try require(TurnNotification.takePendingTarget())
        try check(taken.projectID == projectID)
        try check(taken.roleID == roleID)
        try check(TurnNotification.takePendingTarget() == nil)
    }

    func turnNotificationContentForSuccessAndFailure() throws {
        // 通知标题写清分支和结果，失败时正文是原因首行，太长截到 80 字。
        let success = TurnNotification.content(roleName: "开发", outcome: .success)
        try check(success.title == "开发 已完成一轮")
        try check(success.body == "点击查看回复")
        let failed = TurnNotification.content(roleName: "测试", outcome: .failed, error: "连接超时\n第二行")
        try check(failed.title == "测试 执行失败")
        try check(failed.body == "连接超时")
        let long = TurnNotification.content(roleName: "测试", outcome: .failed,
                                            error: String(repeating: "错", count: 100))
        try check(long.body.count == 80)
        let empty = TurnNotification.content(roleName: "测试", outcome: .failed, error: nil)
        try check(empty.body == "点击查看失败原因")
    }

    func turnNotificationContentIncludesProjectName() throws {
        // 通知标题带项目名：每个项目都有“开发”“测试”分支，只写分支名
        // 分不清是哪个项目跑完了；项目名为空或只有空格时退回只写分支名。
        let success = TurnNotification.content(roleName: "开发", projectName: "大众三期",
                                               outcome: .success)
        try check(success.title == "大众三期 · 开发 已完成一轮")
        let failed = TurnNotification.content(roleName: "测试", projectName: "埃泰克",
                                              outcome: .failed, error: "连接超时")
        try check(failed.title == "埃泰克 · 测试 执行失败")
        try check(failed.body == "连接超时")
        let blank = TurnNotification.content(roleName: "开发", projectName: "  ",
                                             outcome: .success)
        try check(blank.title == "开发 已完成一轮")
    }

    func turnNotificationSuccessBodyShowsReplyPreview() throws {
        // 成功通知正文带回复首行：扫一眼就知道跑出了什么，不用点进去；
        // 首行是 Markdown 标题、列表、引用标记时把标记去掉，空行跳过，
        // 太长截到 80 字；没摘要或摘要只有标记时退回“点击查看回复”；
        // 失败和中止不带摘要，正文口径不变。
        let plain = TurnNotification.content(roleName: "开发", outcome: .success,
                                             summary: "登录接口已完成，回归全过。\n第二行细节")
        try check(plain.body == "登录接口已完成，回归全过。")
        let heading = TurnNotification.content(roleName: "开发", outcome: .success,
                                               summary: "\n\n## 结论：可以合并\n正文")
        try check(heading.body == "结论：可以合并")
        let list = TurnNotification.content(roleName: "测试", outcome: .success,
                                            summary: "- 三条用例全过")
        try check(list.body == "三条用例全过")
        let long = TurnNotification.content(roleName: "开发", outcome: .success,
                                            summary: String(repeating: "好", count: 100))
        try check(long.body.count == 80)
        let empty = TurnNotification.content(roleName: "开发", outcome: .success,
                                             summary: "  \n## \n")
        try check(empty.body == "点击查看回复")
        let none = TurnNotification.content(roleName: "开发", outcome: .success)
        try check(none.body == "点击查看回复")
        let failed = TurnNotification.content(roleName: "测试", outcome: .failed,
                                              error: "连接超时", summary: "不该露出来")
        try check(failed.body == "连接超时")
    }

    func turnNotificationPreferencePersists() throws {
        // 系统通知默认开着，关掉后重启还在；测完恢复现场，不污染真机偏好。
        let previous = UserDefaults.standard.object(forKey: TurnNotificationPreference.defaultsKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: TurnNotificationPreference.defaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: TurnNotificationPreference.defaultsKey)
            }
        }
        UserDefaults.standard.removeObject(forKey: TurnNotificationPreference.defaultsKey)
        try check(TurnNotificationPreference.load() == true)
        TurnNotificationPreference.save(false)
        try check(TurnNotificationPreference.load() == false)
        TurnNotificationPreference.save(true)
        try check(TurnNotificationPreference.load() == true)
    }

    func turnNotificationFailureOnlyPreference() throws {
        // 只在失败时发通知：默认成功失败都发；开了之后只有失败发，
        // 总开关关着时什么都不发；偏好重启后还在。
        try check(TurnNotification.shouldPost(outcome: .success, enabled: true, failureOnly: false))
        try check(TurnNotification.shouldPost(outcome: .failed, enabled: true, failureOnly: false))
        try check(!TurnNotification.shouldPost(outcome: .success, enabled: true, failureOnly: true))
        try check(TurnNotification.shouldPost(outcome: .failed, enabled: true, failureOnly: true))
        try check(!TurnNotification.shouldPost(outcome: .cancelled, enabled: true, failureOnly: true))
        try check(!TurnNotification.shouldPost(outcome: .failed, enabled: false, failureOnly: false))
        let previous = UserDefaults.standard.object(forKey: TurnNotificationPreference.failureOnlyKey)
        defer {
            if let previous {
                UserDefaults.standard.set(previous, forKey: TurnNotificationPreference.failureOnlyKey)
            } else {
                UserDefaults.standard.removeObject(forKey: TurnNotificationPreference.failureOnlyKey)
            }
        }
        UserDefaults.standard.removeObject(forKey: TurnNotificationPreference.failureOnlyKey)
        try check(TurnNotificationPreference.loadFailureOnly() == false)
        TurnNotificationPreference.saveFailureOnly(true)
        try check(TurnNotificationPreference.loadFailureOnly() == true)
    }

    func turnAttentionNudgesOnlyOnNewCompletion() throws {
        // 轮次完成提醒：只有“多了一条新记录”且应用不在前台时才提醒；
        // 应用在前台不用提醒，新一轮开始清掉旧记录时也不提醒。
        try check(TurnAttention.shouldNudge(oldCount: 0, newCount: 1, appActive: false) == true)
        try check(TurnAttention.shouldNudge(oldCount: 1, newCount: 2, appActive: false) == true)
        try check(TurnAttention.shouldNudge(oldCount: 0, newCount: 1, appActive: true) == false)
        try check(TurnAttention.shouldNudge(oldCount: 1, newCount: 1, appActive: false) == false)
        try check(TurnAttention.shouldNudge(oldCount: 1, newCount: 0, appActive: false) == false)
    }

    func turnLogKeepsOnlyRecentTen() throws {
        // 轮次记录：新记录追加在末尾，只留最近 10 条；旧数据缺字段按默认值补。
        var records: [TurnRecord] = []
        for index in 1...12 {
            records = TurnLog.appending(
                TurnRecord(started: Date(timeIntervalSince1970: TimeInterval(index)),
                           duration: TimeInterval(index), outcome: .success),
                to: records)
        }
        try check(records.count == 10)
        try check(records.first?.duration == 3)
        try check(records.last?.duration == 12)
        let json = """
        {"started":1765440000,"duration":5,"outcome":"failed"}
        """
        let decoded = try JSONDecoder().decode(TurnRecord.self, from: Data(json.utf8))
        try check(decoded.outcome == .failed)
        try check(decoded.duration == 5)
        try check(decoded.error == nil)
        let empty = try JSONDecoder().decode(TurnRecord.self, from: Data("{}".utf8))
        try check(empty.outcome == .success)
        try check(empty.duration == 0)
        try check(empty.error == nil)
        try check(empty.model == nil)
        // 回答模型跟着记录走：编解码一圈还在，旧数据没有该字段时为 nil。
        let withModel = TurnRecord(started: Date(timeIntervalSince1970: 200), duration: 3,
                                   outcome: .success, model: "gpt-5")
        let modelRoundTripped = try JSONDecoder().decode(TurnRecord.self,
                                                         from: try JSONEncoder().encode(withModel))
        try check(modelRoundTripped.model == "gpt-5")
        let keptModel = TurnLog.appending(withModel, to: records)
        try check(keptModel.last?.model == "gpt-5")
        // 失败原因跟着记录走：只留最近 10 条时也不丢，编解码一圈还在。
        let withError = TurnRecord(started: Date(timeIntervalSince1970: 100), duration: 2,
                                   outcome: .failed, error: "模拟失败。")
        let kept = TurnLog.appending(withError, to: records)
        try check(kept.last?.error == "模拟失败。")
        let encoded = try JSONEncoder().encode(withError)
        let roundTripped = try JSONDecoder().decode(TurnRecord.self, from: encoded)
        try check(roundTripped.error == "模拟失败。")
    }

    func turnLogSummaryCountsOutcomes() throws {
        // 最近轮次汇总：成功、失败、已中止各几轮一行说清，没有的那类
        // 不写；没有记录时为 nil，分支设置里不显示。
        func record(_ outcome: TurnRecord.Outcome) -> TurnRecord {
            TurnRecord(duration: 1, outcome: outcome)
        }
        try check(TurnLog.summary(of: []) == nil)
        try check(TurnLog.summary(of: [record(.success), record(.success)])
            == "最近 2 轮 · 成功 2")
        try check(TurnLog.summary(of: [record(.success), record(.failed),
                                       record(.failed), record(.cancelled)])
            == "最近 4 轮 · 成功 1 · 失败 2 · 已中止 1")
        try check(TurnLog.summary(of: [record(.failed)]) == "最近 1 轮 · 失败 1")
    }

    func turnLogLineCopiesOneRecord() throws {
        // 最近轮次单行文案：开始时刻、用时、模型、结果一行带走，
        // 失败原因跟在后面；没记模型或原因的旧记录不写那一段。
        let started = Date(timeIntervalSince1970: 0)
        let stamp = RelayTime.fullString(from: started)
        let full = TurnRecord(started: started, duration: 65, outcome: .failed,
                              error: " 模拟失败。 ", model: " gpt-5 ")
        try check(TurnLog.line(full)
            == "\(stamp) · 用时 1 分 05 秒 · gpt-5 · 失败 · 模拟失败。")
        let bare = TurnRecord(started: started, duration: 3, outcome: .success)
        try check(TurnLog.line(bare) == "\(stamp) · 用时 3 秒 · 成功")
        let blank = TurnRecord(started: started, duration: 3, outcome: .cancelled,
                               error: "  ", model: " ")
        try check(TurnLog.line(blank) == "\(stamp) · 用时 3 秒 · 已中止")
    }

    func turnLogTextCopiesAllRecords() throws {
        // 最近轮次整份文案：一行一条、最新在上，和分支设置里列的
        // 顺序一样；没有记录时为空串。
        let started = Date(timeIntervalSince1970: 0)
        let older = TurnRecord(started: started, duration: 3, outcome: .success)
        let newer = TurnRecord(started: started.addingTimeInterval(3600),
                               duration: 65, outcome: .failed,
                               error: "模拟失败。", model: "gpt-5")
        try check(TurnLog.text([older, newer])
            == TurnLog.line(newer) + "\n" + TurnLog.line(older))
        try check(TurnLog.text([older]) == TurnLog.line(older))
        try check(TurnLog.text([]).isEmpty)
    }

    func cardTimelineTextCopiesEvents() throws {
        // 卡片时间线整份文案：一行一个节点，完整时刻和等待时长
        // 一起带走；旧数据没有状态变化时间时只有创建一行。
        let now = Date(timeIntervalSince1970: 86400 * 3)
        let created = now.addingTimeInterval(-86400 * 2)
        let stamp = RelayTime.fullString(from: created)
        let pending = RelayCard(source: UUID(), target: UUID(), title: "一", brief: "一", created: created)
        try check(CardTimeline.text(for: pending, now: now)
            == "创建 · \(stamp)\n已等待 2 天")
        var sent = RelayCard(source: UUID(), target: UUID(), title: "二", brief: "二",
                             status: .sent, created: created)
        sent.updated = now.addingTimeInterval(-3600)
        let sentStamp = RelayTime.fullString(from: sent.updated ?? created)
        try check(CardTimeline.text(for: sent, now: now)
            == "创建 · \(stamp)\n已送达 · \(sentStamp)\n创建到已送达共 1 天")
        var legacy = RelayCard(source: UUID(), target: UUID(), title: "三", brief: "三",
                               status: .sent, created: created)
        legacy.updated = nil
        try check(CardTimeline.text(for: legacy, now: now)
            == "创建 · \(stamp)\n创建到已送达共 不到 1 分钟")
    }

    func recentTurnsRecordSuccessAndFailure() async throws {
        // 最近轮次：成功和失败的轮次都记进分支记录，成功在后、失败在前；
        // 用时是正数，开始时间是本轮开始的时间。
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            if await attempts.next() == 1 { throw RelayError("模拟失败。") }
            return AgentReply(text: "第二次好了。")
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        let started = Date()
        try check(store.send("核对退款规则"))
        try await waitForTurns(store)
        try check(store.lastTurnError[role.id] == "模拟失败。")
        let failed = try require(store.role?.recentTurns)
        try check(failed.count == 1)
        try check(failed.first?.outcome == .failed)
        try check(failed.first?.error == "模拟失败。")
        // 失败和成功两轮都记下回答模型：默认分支没选具体模型，记提供方名。
        try check(failed.first?.model == "Codex")
        try check((failed.first?.duration ?? -1) >= 0)
        try check((failed.first?.started ?? .distantPast) >= started)
        try check(store.retryLastTurn(for: role.id))
        try await waitForTurns(store)
        let records = try require(store.role?.recentTurns)
        try check(records.count == 2)
        try check(records.map(\.outcome) == [.failed, .success])
        try check(records.last?.error == nil)
        try check(records.last?.model == "Codex")
        try check((records.last?.duration ?? -1) >= 0)
    }

    private func fixture() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appending(path: "devrelay-test-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private func waitForTurns(_ store: RelayStore) async throws {
        for _ in 0..<200 {
            if store.project?.roles.contains(where: { store.isRunning($0.id) }) == false { return }
            try await Task.sleep(for: .milliseconds(10))
        }
        throw RelayError("等待测试轮次完成超时。")
    }
}

private actor Attempts {
    private(set) var count = 0

    func next() -> Int {
        count += 1
        return count
    }
}

private actor AttachmentCalls {
    struct Request: Sendable {
        let prompt: String
        let contents: [String]
    }

    private(set) var requests: [Request] = []

    func record(_ prompt: String, files: [RelayInputFile]) throws {
        requests.append(Request(prompt: prompt, contents: try files.map { try $0.text() }))
    }
}

private actor ModelCalls {
    struct Request: Sendable {
        let role: RelayRole
        let directory: String
        let prompt: String
    }

    private(set) var requests: [Request] = []

    func record(_ role: RelayRole, directory: String = "", prompt: String) {
        requests.append(Request(role: role, directory: directory, prompt: prompt))
    }
}

private actor Calls {
    private(set) var kinds: [RoleKind] = []

    func record(_ kind: RoleKind, _ prompt: String) {
        if !prompt.isEmpty { kinds.append(kind) }
    }
}

private func require<T>(_ value: T?, line: Int = #line) throws -> T {
    guard let value else { throw RelayError("第 \(line) 行缺少预期数据。") }
    return value
}

private func check(_ condition: Bool, line: Int = #line) throws {
    guard condition else { throw RelayError("第 \(line) 行检查失败。") }
}
