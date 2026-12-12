#!/bin/bash
set -euo pipefail

source_directory="$(cd "$(dirname "$0")/.." && pwd)"
temporary_directory="$(mktemp -d)"
trap 'rm -rf "$temporary_directory"' EXIT
cd "$source_directory"

swiftc -swift-version 6 -parse-as-library \
  Sources/DevRelay/Models.swift Sources/DevRelay/RolePrompts.swift Sources/DevRelay/RelayProtocol.swift \
  Sources/DevRelay/ConversationMentions.swift Sources/DevRelay/Attachments.swift Sources/DevRelay/MessageMarkdown.swift \
  Sources/DevRelay/LaunchSupport.swift Sources/DevRelay/RelayStore.swift \
  Sources/DevRelay/ConversationMerge.swift Sources/DevRelay/ConversationScroll.swift \
  Sources/DevRelay/ConversationSearch.swift Sources/DevRelay/SlashCommands.swift \
  Sources/DevRelay/SentPromptHistory.swift Sources/DevRelay/MessageJump.swift Sources/DevRelay/VisitHistory.swift \
  Sources/DevRelay/CardFilter.swift Sources/DevRelay/ConversationExport.swift Sources/DevRelay/QuickSwitch.swift \
  Sources/DevRelay/RoleOrdering.swift Sources/DevRelay/MessageQuote.swift Sources/DevRelay/CardExport.swift \
  Sources/DevRelay/CardTimeline.swift Sources/DevRelay/ComposerDrafts.swift Sources/DevRelay/KeyboardShortcuts.swift \
  Sources/DevRelay/PromptTemplates.swift Sources/DevRelay/AcceptanceChecklist.swift \
  Sources/DevRelay/BranchAttachments.swift Sources/DevRelay/RecentRoles.swift \
  Sources/DevRelay/MessageDays.swift Sources/DevRelay/RoleStatus.swift Sources/DevRelay/MessageSpeakerFilter.swift \
  Sources/DevRelay/MessageFold.swift Sources/DevRelay/CardOverdue.swift Sources/DevRelay/CardGrouping.swift \
  Sources/DevRelay/CardReview.swift \
  Sources/DevRelay/ConversationStarters.swift Sources/DevRelay/RoleSearch.swift Sources/DevRelay/MessageCopy.swift Sources/DevRelay/RecentProjects.swift \
  Sources/DevRelay/MessageQueue.swift Sources/DevRelay/GlobalSearch.swift Sources/DevRelay/GlobalSearchPreferences.swift Sources/DevRelay/HandoffPanePreferences.swift Sources/DevRelay/AttachmentListPreferences.swift Sources/DevRelay/CardLinks.swift \
  Sources/DevRelay/ModelCycle.swift Sources/DevRelay/TurnStats.swift Sources/DevRelay/ModelAvailability.swift \
  Sources/DevRelay/PendingOverview.swift Sources/DevRelay/StarredOverview.swift Sources/DevRelay/DataBackup.swift \
  Sources/DevRelay/UnreadJump.swift Sources/DevRelay/RoleNaming.swift \
  Sources/DevRelay/AttachmentSize.swift Sources/DevRelay/GitBranch.swift \
  Sources/DevRelay/AttachmentExport.swift Sources/DevRelay/ConversationPDF.swift Sources/DevRelay/RoleConfigText.swift \
  Sources/DevRelay/ConnectionTest.swift \
  Sources/DevRelay/ProjectDelete.swift Sources/DevRelay/ClearConversation.swift \
  Sources/DevRelay/ProjectOrdering.swift \
  Sources/DevRelay/SessionChoiceFilter.swift Sources/DevRelay/RecentSearches.swift \
  Sources/DevRelay/AppearancePreference.swift Sources/DevRelay/SidebarWidth.swift \
  Sources/DevRelay/HandoffPaneWidth.swift \
  Sources/DevRelay/TurnNotification.swift Sources/DevRelay/DayCollapse.swift \
  Sources/DevRelay/DiagnosticExport.swift \
  Sources/DevRelay/CodexAdapter.swift Sources/DevRelay/CodexTransport.swift \
  Sources/DevRelay/ClaudeAdapter.swift Sources/DevRelay/CompatibleAdapter.swift \
  Tests/DevRelayTests/AdapterSamples.swift Tests/DevRelayTests/WorkflowTests.swift -o "$temporary_directory/check-workflow"
"$temporary_directory/check-workflow"
