<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${course.title}" /> | EduPro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
    <style>
        body { font-family:'Inter',sans-serif; background:#f8fafc; color:#1e293b; }
        .page-hero {
            background: linear-gradient(135deg, #0f172a 0%, #4f46e5 55%, #7c3aed 100%);
            padding: 3rem 0 5.5rem; color:white;
            border-radius: 0 0 40px 40px; margin-bottom: -3.5rem;
            box-shadow: 0 15px 40px rgba(79,70,229,0.25);
        }
        .nav-tabs { border-bottom: none; gap: 0.6rem; justify-content: center; margin-bottom: 2rem; flex-wrap: wrap; }
        .nav-tabs .nav-link {
            border: none; border-radius: 50px;
            padding: 0.72rem 1.4rem; font-weight: 600;
            color: #475569; background: white;
            box-shadow: 0 2px 10px rgba(0,0,0,0.06);
            transition: all 0.2s ease;
        }
        .nav-tabs .nav-link:hover { color: #4f46e5; transform: translateY(-2px); }
        .nav-tabs .nav-link.active {
            background: linear-gradient(135deg,#4f46e5,#7c3aed);
            color: white; box-shadow: 0 8px 20px rgba(79,70,229,0.3);
        }
        .nav-tabs .nav-link.active .badge { background: rgba(255,255,255,0.22) !important; color: white !important; }
        .content-card {
            background: white; border-radius: 20px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.06); border: 1px solid rgba(15,23,42,0.06);
            padding: 1.75rem; margin-bottom: 2rem;
        }
        .item-row {
            padding: 1rem; border-radius: 12px; border: 1px solid #f1f5f9;
            transition: all 0.2s ease; margin-bottom: 0.85rem;
            display: flex; align-items: center; justify-content: space-between; gap: 1rem;
        }
        .item-row:hover { background: #f8fafc; border-color: #e2e8f0; }
        .item-icon {
            width: 48px; height: 48px; border-radius: 12px; flex-shrink: 0;
            display: flex; align-items: center; justify-content: center;
            font-size: 1.4rem; margin-right: 1rem;
        }
        .icon-video { background: #e0e7ff; color: #4f46e5; }
        .icon-assignment { background: #fce7f3; color: #db2777; }
        .icon-exam { background: #dcfce7; color: #059669; }
        .btn-action { border-radius: 50px; padding: 0.45rem 1.2rem; font-weight: 600; transition: all 0.2s; }

        /* Notes Explorer */
        .notes-toolbar {
            background: white; border-radius: 16px; padding: 1rem 1.25rem;
            border: 1px solid #e2e8f0; box-shadow: 0 2px 12px rgba(0,0,0,0.04);
            margin-bottom: 1.25rem;
        }
        .notes-sidebar {
            background: white; border-radius: 18px; border: 1px solid #e2e8f0;
            box-shadow: 0 4px 18px rgba(0,0,0,0.04); overflow: hidden;
            max-height: 76vh; overflow-y: auto; position: sticky; top: 88px;
        }
        .notes-sidebar .accordion-button {
            font-size: 0.88rem; font-weight: 700; color: #1e293b;
            background: #ffffff; padding: 0.85rem 1rem;
            box-shadow: none;
        }
        .notes-sidebar .accordion-button:not(.collapsed) {
            background: #eef2ff; color: #4338ca;
        }
        .notes-sidebar .accordion-body { padding: 0.35rem 0.5rem 0.65rem; background: #fafbff; }
        .note-item-btn {
            width: 100%; text-align: left; border: none; background: transparent;
            padding: 0.5rem 0.65rem; border-radius: 10px;
            display: flex; align-items: flex-start; gap: 0.5rem;
            font-size: 0.82rem; color: #334155; transition: all 0.15s;
            margin-bottom: 2px;
        }
        .note-item-btn:hover { background: #e0e7ff; color: #312e81; }
        .note-item-btn.active { background: #4f46e5; color: #ffffff; font-weight: 600; }
        .note-item-btn.completed:not(.active) .note-check-icon { color: #10b981; }
        .note-item-btn.active .note-check-icon { color: #ffffff; }
        .note-check-icon { font-size: 0.9rem; margin-top: 1px; color: #cbd5e1; flex-shrink: 0; }

        .note-reader {
            background: white; border-radius: 18px; border: 1px solid #e2e8f0;
            box-shadow: 0 4px 20px rgba(0,0,0,0.05); padding: 1.75rem; min-height: 480px;
        }
        .note-reader-header {
            border-bottom: 1px solid #e2e8f0; padding-bottom: 1rem; margin-bottom: 1.5rem;
        }

        /* Rendered Markdown Styling */
        .note-markdown { font-size: 0.95rem; line-height: 1.72; color: #1e293b; overflow-wrap: anywhere; }
        .note-markdown h1, .note-markdown h2, .note-markdown h3, .note-markdown h4 {
            font-weight: 700; color: #0f172a; margin-top: 1.5rem; margin-bottom: 0.7rem;
        }
        .note-markdown h2 { font-size: 1.35rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 0.35rem; }
        .note-markdown h3 { font-size: 1.12rem; }
        .note-markdown code {
            font-family: 'JetBrains Mono', monospace; font-size: 0.86em;
            background: #f1f5f9; color: #be185d; padding: 0.14rem 0.4rem; border-radius: 6px;
        }
        .code-block-wrapper { position: relative; margin: 1rem 0 1.25rem; }
        .code-block-wrapper pre {
            background: #0f172a; color: #e2e8f0; border-radius: 14px;
            padding: 1.1rem 1.2rem; overflow-x: auto; margin: 0;
            font-family: 'JetBrains Mono', monospace; font-size: 0.84rem; line-height: 1.58;
        }
        .code-block-wrapper pre code {
            background: transparent; color: inherit; padding: 0; font-size: inherit;
        }
        .copy-code-btn {
            position: absolute; top: 8px; right: 10px;
            background: rgba(255,255,255,0.12); color: #e2e8f0;
            border: 1px solid rgba(255,255,255,0.18); border-radius: 8px;
            padding: 0.2rem 0.55rem; font-size: 0.72rem; cursor: pointer;
            transition: background 0.15s;
        }
        .copy-code-btn:hover { background: rgba(255,255,255,0.24); }
        .note-markdown table {
            width: 100%; border-collapse: collapse; margin: 1rem 0 1.25rem;
            font-size: 0.87rem; display: block; overflow-x: auto;
        }
        .note-markdown th {
            background: #f1f5f9; color: #0f172a; font-weight: 700;
            padding: 0.65rem 0.85rem; border: 1px solid #cbd5e1;
        }
        .note-markdown td {
            padding: 0.6rem 0.85rem; border: 1px solid #e2e8f0; vertical-align: top;
        }
        .note-markdown tr:nth-child(even) td { background: #f8fafc; }
        .note-markdown blockquote {
            border-left: 4px solid #6366f1; background: #eef2ff;
            padding: 0.85rem 1.1rem; border-radius: 0 12px 12px 0;
            margin: 1rem 0; color: #312e81;
        }
        .note-markdown blockquote.alert-warning { border-left-color: #f59e0b; background: #fffbeb; color: #78350f; }
        .note-markdown blockquote.alert-tip { border-left-color: #10b981; background: #ecfdf5; color: #065f46; }
        .note-markdown blockquote.alert-important { border-left-color: #7c3aed; background: #f5f3ff; color: #4c1d95; }
        .mermaid-box {
            background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 14px;
            padding: 1rem; margin: 1.1rem 0; overflow-x: auto; text-align: center;
        }
        .mermaid-box svg { max-width: 100%; height: auto; }
        .note-reader-nav {
            border-top: 1px solid #e2e8f0; padding-top: 1rem; margin-top: 1.75rem;
        }
        @media print {
            header, footer, .page-hero, .nav-tabs, .notes-toolbar, .notes-sidebar,
            .note-reader-nav, .note-action-btns, .copy-code-btn { display: none !important; }
            .note-reader { border: none; box-shadow: none; padding: 0; }
            .col-lg-8 { width: 100% !important; max-width: 100% !important; flex: 0 0 100% !important; }
        }
    </style>
</head>
<body>
    <jsp:include page="/WEB-INF/views/common/sheader.jsp" />

    <c:set var="defaultToNotes" value="${empty videos and not empty notes}" />

    <!-- Hero -->
    <div class="page-hero text-center">
        <div class="container">
            <a href="/s-courses" class="btn btn-sm btn-outline-light rounded-pill mb-3" style="border:1px solid rgba(255,255,255,0.28);">
                <i class="bi bi-arrow-left me-1"></i> Back to My Courses
            </a>
            <h1 class="display-6 fw-bold text-white mb-2" style="letter-spacing:-0.8px;"><c:out value="${course.title}" /></h1>
            <p class="text-white mb-0 mx-auto" style="opacity:0.8; max-width:680px;"><c:out value="${course.description}" /></p>
        </div>
    </div>

    <div class="container mb-5 mt-5 pt-3">

        <!-- Tabs -->
        <ul class="nav nav-tabs" id="courseTabs" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link ${defaultToNotes ? '' : 'active'}" id="videos-tab" data-bs-toggle="tab" data-bs-target="#videos" type="button" role="tab">
                    <i class="bi bi-play-circle-fill me-2"></i>Video Lectures
                    <span class="badge bg-light text-dark ms-1 rounded-pill">${empty videos ? 0 : videos.size()}</span>
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link ${defaultToNotes ? 'active' : ''}" id="notes-tab" data-bs-toggle="tab" data-bs-target="#notes" type="button" role="tab">
                    <i class="bi bi-journal-bookmark-fill me-2"></i>Notes
                    <span class="badge bg-light text-dark ms-1 rounded-pill">${empty notesCount ? 0 : notesCount}</span>
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="interview-tab" data-bs-toggle="tab" data-bs-target="#interview" type="button" role="tab">
                    <i class="bi bi-patch-question-fill me-2"></i>Interview Q&amp;A
                    <span class="badge bg-light text-dark ms-1 rounded-pill">${empty interviewCount ? 0 : interviewCount}</span>
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="assignments-tab" data-bs-toggle="tab" data-bs-target="#assignments" type="button" role="tab">
                    <i class="bi bi-journal-text me-2"></i>Assignments
                    <span class="badge bg-light text-dark ms-1 rounded-pill">${empty assignments ? 0 : assignments.size()}</span>
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="exams-tab" data-bs-toggle="tab" data-bs-target="#exams" type="button" role="tab">
                    <i class="bi bi-file-earmark-check-fill me-2"></i>Exams
                    <span class="badge bg-light text-dark ms-1 rounded-pill">${empty exams ? 0 : exams.size()}</span>
                </button>
            </li>
        </ul>

        <!-- Tab Content -->
        <div class="tab-content" id="courseTabsContent">

            <!-- Videos Tab -->
            <div class="tab-pane fade ${defaultToNotes ? '' : 'show active'}" id="videos" role="tabpanel">
                <div class="content-card">
                    <h5 class="fw-bold mb-4">Course Lectures</h5>
                    <c:choose>
                        <c:when test="${empty videos}">
                            <div class="text-center py-4 text-muted">
                                <i class="bi bi-camera-video-off fs-1 d-block mb-2 text-secondary opacity-50"></i>
                                No video lectures available for this course yet.
                            </div>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="video" items="${videos}">
                                <div class="item-row">
                                    <div class="d-flex align-items-center">
                                        <div class="item-icon icon-video"><i class="bi bi-play-fill"></i></div>
                                        <div>
                                            <h6 class="fw-bold mb-1"><c:out value="${video.title}" /></h6>
                                            <small class="text-muted"><i class="bi bi-file-earmark-play me-1"></i><c:out value="${not empty video.originalFileName ? video.originalFileName : 'Lecture Video'}" /></small>
                                        </div>
                                    </div>
                                    <a href="/s-watch/${video.id}" class="btn btn-outline-primary btn-action">Watch <i class="bi bi-chevron-right ms-1"></i></a>
                                </div>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Notes Tab (Section-Wise!) -->
            <div class="tab-pane fade ${defaultToNotes ? 'show active' : ''}" id="notes" role="tabpanel">
                <c:choose>
                    <c:when test="${empty notesBySection}">
                        <div class="content-card text-center py-5 text-muted">
                            <i class="bi bi-journal-x fs-1 d-block mb-2 text-secondary opacity-50"></i>
                            <h5 class="fw-bold text-secondary">No notes available yet</h5>
                            <p class="mb-0 small">Study notes for this course will appear here once published.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <!-- Toolbar: Search + Progress -->
                        <div class="notes-toolbar d-flex flex-wrap align-items-center justify-content-between gap-3">
                            <div class="position-relative flex-grow-1" style="max-width:420px;">
                                <i class="bi bi-search position-absolute top-50 start-0 translate-middle-y ms-3 text-muted"></i>
                                <input type="text" id="noteSearchInput" class="form-control rounded-pill ps-5" placeholder="Search sections or topics (e.g., polymorphism, builder)..." oninput="filterCourseNotes()">
                            </div>
                            <div class="d-flex align-items-center gap-3 flex-wrap">
                                <div style="min-width:190px;">
                                    <div class="d-flex justify-content-between small fw-semibold mb-1">
                                        <span class="text-muted">Notes Progress</span>
                                        <span id="notesProgressLabel" class="text-primary">0 / ${notesCount}</span>
                                    </div>
                                    <div class="progress" style="height:8px;border-radius:50px;">
                                        <div id="notesProgressBar" class="progress-bar" style="width:0%;background:linear-gradient(90deg,#4f46e5,#10b981);"></div>
                                    </div>
                                </div>
                                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3 fw-semibold" onclick="toggleAllSections()">
                                    <i class="bi bi-arrows-expand me-1"></i><span id="toggleAllLabel">Expand All</span>
                                </button>
                            </div>
                        </div>

                        <div class="row g-4 align-items-start">
                            <!-- Left Column: Section Accordion -->
                            <div class="col-lg-4">
                                <div class="notes-sidebar">
                                    <div class="accordion accordion-flush" id="notesAccordion">
                                        <c:forEach var="entry" items="${notesBySection}" varStatus="secStatus">
                                            <c:set var="secId" value="noteSection_${secStatus.index}" />
                                            <div class="accordion-item note-section-item" data-section-name="${fn:escapeXml(fn:toLowerCase(entry.key))}">
                                                <h2 class="accordion-header">
                                                    <button class="accordion-button ${secStatus.index == 0 ? '' : 'collapsed'}" type="button"
                                                            data-bs-toggle="collapse" data-bs-target="#${secId}"
                                                            aria-expanded="${secStatus.index == 0 ? 'true' : 'false'}" aria-controls="${secId}">
                                                        <span class="d-flex align-items-center justify-content-between w-100 me-2">
                                                            <span><c:out value="${entry.key}" /></span>
                                                            <span class="badge bg-secondary bg-opacity-10 text-secondary rounded-pill ms-2 section-count-badge">${entry.value.size()}</span>
                                                        </span>
                                                    </button>
                                                </h2>
                                                <div id="${secId}" class="accordion-collapse collapse ${secStatus.index == 0 ? 'show' : ''}">
                                                    <div class="accordion-body">
                                                        <c:forEach var="note" items="${entry.value}">
                                                            <button type="button"
                                                                    class="note-item-btn"
                                                                    id="note-btn-${note.id}"
                                                                    data-note-id="${note.id}"
                                                                    data-note-title="${fn:escapeXml(note.title)}"
                                                                    data-note-section="${fn:escapeXml(note.sectionName)}"
                                                                    data-search-text="${fn:escapeXml(fn:toLowerCase(note.title))} ${fn:escapeXml(fn:toLowerCase(note.sectionName))} ${fn:escapeXml(fn:toLowerCase(note.summary))}"
                                                                    onclick="openNote('${note.id}')">
                                                                <i class="bi bi-check-circle-fill note-check-icon"></i>
                                                                <span><c:out value="${note.title}" /></span>
                                                            </button>
                                                        </c:forEach>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                    <div id="noNoteMatches" class="text-center text-muted small py-4 d-none">
                                        <i class="bi bi-search d-block fs-4 mb-1"></i>No matching notes found.
                                    </div>
                                </div>
                            </div>

                            <!-- Right Column: Active Note Reader -->
                            <div class="col-lg-8">
                                <div class="note-reader" id="noteReaderCard">
                                    <div class="note-reader-header">
                                        <div class="d-flex flex-wrap align-items-start justify-content-between gap-2">
                                            <div>
                                                <span id="readerSectionBadge" class="badge bg-primary bg-opacity-10 text-primary rounded-pill px-3 py-1 mb-2 fw-semibold"></span>
                                                <h3 id="readerTitle" class="fw-bold mb-0" style="color:#0f172a;">Select a note to start reading</h3>
                                            </div>
                                            <div class="d-flex gap-2 flex-wrap note-action-btns">
                                                <button type="button" id="markCompleteBtn" class="btn btn-sm btn-outline-success rounded-pill px-3 fw-semibold" onclick="toggleCurrentComplete()">
                                                    <i class="bi bi-check2-circle me-1"></i>Mark Read
                                                </button>
                                                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3 fw-semibold" onclick="downloadCurrentNote()" title="Download Markdown">
                                                    <i class="bi bi-download"></i>
                                                </button>
                                                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3 fw-semibold" onclick="window.print()" title="Print Note">
                                                    <i class="bi bi-printer"></i>
                                                </button>
                                            </div>
                                        </div>
                                    </div>

                                    <div id="readerContent" class="note-markdown">
                                        <p class="text-muted">Pick any topic from the sections on the left to read notes, code examples, and diagrams.</p>
                                    </div>

                                    <div class="note-reader-nav d-flex justify-content-between align-items-center gap-2 flex-wrap">
                                        <button type="button" id="prevNoteBtn" class="btn btn-outline-primary btn-action" onclick="navigateNote(-1)">
                                            <i class="bi bi-arrow-left me-1"></i> Previous
                                        </button>
                                        <span id="notePositionLabel" class="small text-muted fw-semibold"></span>
                                        <button type="button" id="nextNoteBtn" class="btn btn-primary btn-action" onclick="navigateNote(1)">
                                            Next <i class="bi bi-arrow-right ms-1"></i>
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Safe, lossless raw markdown payloads -->
                        <div class="d-none" id="noteRawStore">
                            <c:forEach var="note" items="${notes}">
                                <textarea id="note-raw-${note.id}"><c:out value="${note.content}" /></textarea>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Interview Questions Tab -->
            <div class="tab-pane fade" id="interview" role="tabpanel">
                <c:choose>
                    <c:when test="${empty interviewBySection}">
                        <div class="content-card text-center py-5 text-muted">
                            <i class="bi bi-patch-question fs-1 d-block mb-2 text-secondary opacity-50"></i>
                            <h5 class="fw-bold text-secondary">No interview questions available yet</h5>
                            <p class="mb-0 small">Interview Q&amp;A for this course will appear here once published.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <!-- Toolbar: Search + Progress -->
                        <div class="notes-toolbar d-flex flex-wrap align-items-center justify-content-between gap-3">
                            <div class="position-relative flex-grow-1" style="max-width:440px;">
                                <i class="bi bi-search position-absolute top-50 start-0 translate-middle-y ms-3 text-muted"></i>
                                <input type="text" id="iqSearchInput" class="form-control rounded-pill ps-5" placeholder="Search interview questions (e.g., JIT, WORA, pass-by-value, GC)..." oninput="iqExplorer.filter()">
                            </div>
                            <div class="d-flex align-items-center gap-3 flex-wrap">
                                <div style="min-width:190px;">
                                    <div class="d-flex justify-content-between small fw-semibold mb-1">
                                        <span class="text-muted">Practiced</span>
                                        <span id="iqProgressLabel" class="text-primary">0 / ${interviewCount}</span>
                                    </div>
                                    <div class="progress" style="height:8px;border-radius:50px;">
                                        <div id="iqProgressBar" class="progress-bar" style="width:0%;background:linear-gradient(90deg,#f59e0b,#10b981);"></div>
                                    </div>
                                </div>
                                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3 fw-semibold" onclick="iqExplorer.toggleAll()">
                                    <i class="bi bi-arrows-expand me-1"></i><span id="iqToggleAllLabel">Collapse All</span>
                                </button>
                            </div>
                        </div>

                        <div class="row g-4 align-items-start">
                            <div class="col-lg-4">
                                <div class="notes-sidebar">
                                    <div class="accordion accordion-flush" id="iqAccordion">
                                        <c:forEach var="entry" items="${interviewBySection}" varStatus="secStatus">
                                            <c:set var="iqSecId" value="iqSection_${secStatus.index}" />
                                            <div class="accordion-item iq-section-item">
                                                <h2 class="accordion-header">
                                                    <button class="accordion-button ${secStatus.index == 0 ? '' : 'collapsed'}" type="button"
                                                            data-bs-toggle="collapse" data-bs-target="#${iqSecId}"
                                                            aria-expanded="${secStatus.index == 0 ? 'true' : 'false'}" aria-controls="${iqSecId}">
                                                        <span class="d-flex align-items-center justify-content-between w-100 me-2">
                                                            <span><c:out value="${entry.key}" /></span>
                                                            <span class="badge bg-warning bg-opacity-25 text-dark rounded-pill ms-2 section-count-badge">${entry.value.size()}</span>
                                                        </span>
                                                    </button>
                                                </h2>
                                                <div id="${iqSecId}" class="accordion-collapse collapse show">
                                                    <div class="accordion-body">
                                                        <c:forEach var="iq" items="${entry.value}">
                                                            <button type="button"
                                                                    class="note-item-btn iq-item-btn"
                                                                    id="iq-btn-${iq.id}"
                                                                    data-note-id="${iq.id}"
                                                                    data-note-title="${fn:escapeXml(iq.title)}"
                                                                    data-note-section="${fn:escapeXml(iq.sectionName)}"
                                                                    data-search-text="${fn:escapeXml(fn:toLowerCase(iq.title))} ${fn:escapeXml(fn:toLowerCase(iq.sectionName))} ${fn:escapeXml(fn:toLowerCase(iq.summary))}"
                                                                    onclick="iqExplorer.open('${iq.id}')">
                                                                <i class="bi bi-check-circle-fill note-check-icon"></i>
                                                                <span><c:out value="${iq.title}" /></span>
                                                            </button>
                                                        </c:forEach>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                    <div id="iqNoMatches" class="text-center text-muted small py-4 d-none">
                                        <i class="bi bi-search d-block fs-4 mb-1"></i>No matching interview questions found.
                                    </div>
                                </div>
                            </div>

                            <div class="col-lg-8">
                                <div class="note-reader" id="iqReaderCard">
                                    <div class="note-reader-header">
                                        <div class="d-flex flex-wrap align-items-start justify-content-between gap-2">
                                            <div>
                                                <span id="iqSectionBadge" class="badge bg-warning bg-opacity-25 text-dark rounded-pill px-3 py-1 mb-2 fw-semibold"></span>
                                                <h3 id="iqTitle" class="fw-bold mb-0" style="color:#0f172a;">Select a question set to start practicing</h3>
                                            </div>
                                            <div class="d-flex gap-2 flex-wrap note-action-btns">
                                                <button type="button" id="iqMarkCompleteBtn" class="btn btn-sm btn-outline-success rounded-pill px-3 fw-semibold" onclick="iqExplorer.toggleComplete()">
                                                    <i class="bi bi-check2-circle me-1"></i>Mark Practiced
                                                </button>
                                                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3 fw-semibold" onclick="iqExplorer.download()" title="Download Markdown">
                                                    <i class="bi bi-download"></i>
                                                </button>
                                                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3 fw-semibold" onclick="window.print()" title="Print Questions">
                                                    <i class="bi bi-printer"></i>
                                                </button>
                                            </div>
                                        </div>
                                    </div>

                                    <div id="iqContent" class="note-markdown">
                                        <p class="text-muted">Pick any category on the left to review interview questions, clear answers, and Java code examples.</p>
                                    </div>

                                    <div class="note-reader-nav d-flex justify-content-between align-items-center gap-2 flex-wrap">
                                        <button type="button" id="iqPrevBtn" class="btn btn-outline-primary btn-action" onclick="iqExplorer.navigate(-1)">
                                            <i class="bi bi-arrow-left me-1"></i> Previous
                                        </button>
                                        <span id="iqPositionLabel" class="small text-muted fw-semibold"></span>
                                        <button type="button" id="iqNextBtn" class="btn btn-primary btn-action" onclick="iqExplorer.navigate(1)">
                                            Next <i class="bi bi-arrow-right ms-1"></i>
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="d-none" id="iqRawStore">
                            <c:forEach var="iq" items="${interviewNotes}">
                                <textarea id="iq-raw-${iq.id}"><c:out value="${iq.content}" /></textarea>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Assignments Tab -->
            <div class="tab-pane fade" id="assignments" role="tabpanel">
                <div class="content-card">
                    <h5 class="fw-bold mb-4">Assignments</h5>
                    <c:choose>
                        <c:when test="${empty assignments}">
                            <div class="text-center py-4 text-muted">No assignments available.</div>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="asg" items="${assignments}">
                                <div class="item-row">
                                    <div class="d-flex align-items-center">
                                        <div class="item-icon icon-assignment"><i class="bi bi-file-text-fill"></i></div>
                                        <div>
                                            <h6 class="fw-bold mb-1"><c:out value="${asg.title}" /></h6>
                                            <small class="text-muted">Due: <c:out value="${asg.dueDate != null ? asg.dueDate : 'TBD'}" /></small>
                                        </div>
                                    </div>
                                    <a href="/s-assignments" class="btn btn-outline-secondary btn-action">Go to Assignments</a>
                                </div>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Exams Tab -->
            <div class="tab-pane fade" id="exams" role="tabpanel">
                <div class="content-card">
                    <h5 class="fw-bold mb-4">Exams & Assessments</h5>
                    <c:choose>
                        <c:when test="${empty exams}">
                            <div class="text-center py-4 text-muted">No exams mapped to this course.</div>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="ex" items="${exams}">
                                <div class="item-row">
                                    <div class="d-flex align-items-center">
                                        <div class="item-icon icon-exam"><i class="bi bi-laptop"></i></div>
                                        <div>
                                            <h6 class="fw-bold mb-1"><c:out value="${ex.title}" /></h6>
                                            <small class="text-muted">Duration: ${ex.timeLimit} mins | Status: <span class="badge ${ex.status == 'Live' ? 'bg-success' : 'bg-secondary'}"><c:out value="${ex.status}" /></span></small>
                                        </div>
                                    </div>
                                    <c:choose>
                                        <c:when test="${ex.status == 'Live'}">
                                            <a href="/student/exams" class="btn btn-success btn-action">Take Exam</a>
                                        </c:when>
                                        <c:otherwise>
                                            <button class="btn btn-outline-secondary btn-action" disabled>Unavailable</button>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

        </div>
    </div>

    <jsp:include page="/WEB-INF/views/common/sfooter.jsp" />

    <!-- Markdown + XSS Sanitizer + Mermaid Diagram Renderer -->
    <script src="https://cdn.jsdelivr.net/npm/marked@12.0.2/marked.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/dompurify@3.1.6/dist/purify.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/mermaid@10.9.1/dist/mermaid.min.js"></script>
    <script>
        (function () {
            const courseId = '${course.id}';
            const storageKey = 'lms_notes_read_' + courseId;
            const noteButtons = Array.prototype.slice.call(document.querySelectorAll('.note-item-btn'));
            if (noteButtons.length === 0) return;

            let currentNoteId = null;
            let allExpanded = false;

            if (window.mermaid) {
                mermaid.initialize({ startOnLoad: false, theme: 'default', securityLevel: 'strict' });
            }
            if (window.marked) {
                marked.setOptions({ gfm: true, breaks: false });
            }

            function getCompletedSet() {
                try {
                    const saved = JSON.parse(localStorage.getItem(storageKey) || '[]');
                    return new Set(Array.isArray(saved) ? saved.map(String) : []);
                } catch (e) {
                    return new Set();
                }
            }

            function saveCompletedSet(setObj) {
                try {
                    localStorage.setItem(storageKey, JSON.stringify(Array.from(setObj)));
                } catch (e) { /* ignore quota errors */ }
            }

            function updateProgressUI() {
                const completed = getCompletedSet();
                let doneCount = 0;
                noteButtons.forEach(function (btn) {
                    const id = btn.getAttribute('data-note-id');
                    if (completed.has(id)) {
                        btn.classList.add('completed');
                        doneCount++;
                    } else {
                        btn.classList.remove('completed');
                    }
                });
                const total = noteButtons.length;
                const pct = total > 0 ? Math.round((doneCount * 100) / total) : 0;
                const label = document.getElementById('notesProgressLabel');
                const bar = document.getElementById('notesProgressBar');
                if (label) label.textContent = doneCount + ' / ' + total + ' (' + pct + '%)';
                if (bar) bar.style.width = pct + '%';

                const markBtn = document.getElementById('markCompleteBtn');
                if (markBtn && currentNoteId) {
                    if (completed.has(currentNoteId)) {
                        markBtn.classList.remove('btn-outline-success');
                        markBtn.classList.add('btn-success');
                        markBtn.innerHTML = '<i class="bi bi-check2-all me-1"></i>Completed';
                    } else {
                        markBtn.classList.remove('btn-success');
                        markBtn.classList.add('btn-outline-success');
                        markBtn.innerHTML = '<i class="bi bi-check2-circle me-1"></i>Mark Read';
                    }
                }
            }

            function enhanceCodeAndDiagrams(container) {
                // Convert ```mermaid blocks to live diagrams
                const mermaidBlocks = container.querySelectorAll('pre > code.language-mermaid');
                const mermaidDivs = [];
                mermaidBlocks.forEach(function (codeEl, idx) {
                    const raw = codeEl.textContent || '';
                    const wrapper = document.createElement('div');
                    wrapper.className = 'mermaid-box';
                    const mDiv = document.createElement('div');
                    mDiv.className = 'mermaid';
                    mDiv.id = 'mmd-' + currentNoteId + '-' + idx + '-' + Date.now();
                    mDiv.textContent = raw;
                    wrapper.appendChild(mDiv);
                    const pre = codeEl.parentElement;
                    pre.parentElement.replaceChild(wrapper, pre);
                    mermaidDivs.push(mDiv);
                });

                if (mermaidDivs.length > 0 && window.mermaid) {
                    mermaid.run({ nodes: mermaidDivs }).catch(function () { /* keep readable text fallback */ });
                }

                // Add copy buttons to remaining code blocks
                container.querySelectorAll('pre').forEach(function (preEl) {
                    if (preEl.parentElement && preEl.parentElement.classList.contains('code-block-wrapper')) return;
                    const wrap = document.createElement('div');
                    wrap.className = 'code-block-wrapper';
                    preEl.parentElement.insertBefore(wrap, preEl);
                    wrap.appendChild(preEl);

                    const btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'copy-code-btn';
                    btn.innerHTML = '<i class="bi bi-clipboard me-1"></i>Copy';
                    btn.addEventListener('click', function () {
                        const txt = preEl.innerText || '';
                        if (navigator.clipboard && navigator.clipboard.writeText) {
                            navigator.clipboard.writeText(txt).then(function () {
                                btn.innerHTML = '<i class="bi bi-check2 me-1"></i>Copied';
                                setTimeout(function () { btn.innerHTML = '<i class="bi bi-clipboard me-1"></i>Copy'; }, 1500);
                            });
                        }
                    });
                    wrap.appendChild(btn);
                });

                // Style GitHub-style callouts [!NOTE], [!TIP], [!IMPORTANT], [!WARNING]
                container.querySelectorAll('blockquote').forEach(function (bq) {
                    const txt = (bq.textContent || '').trim();
                    if (txt.indexOf('[!WARNING]') === 0 || txt.indexOf('[!CAUTION]') === 0) {
                        bq.classList.add('alert-warning');
                    } else if (txt.indexOf('[!TIP]') === 0) {
                        bq.classList.add('alert-tip');
                    } else if (txt.indexOf('[!IMPORTANT]') === 0) {
                        bq.classList.add('alert-important');
                    }
                    bq.innerHTML = bq.innerHTML.replace(/\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*/g, '<strong>$1:</strong> ');
                });
            }

            window.openNote = function (noteId) {
                const btn = document.getElementById('note-btn-' + noteId);
                const rawEl = document.getElementById('note-raw-' + noteId);
                if (!btn || !rawEl) return;

                currentNoteId = String(noteId);
                noteButtons.forEach(function (b) { b.classList.remove('active'); });
                btn.classList.add('active');

                // Ensure parent accordion section is expanded
                const collapseDiv = btn.closest('.accordion-collapse');
                if (collapseDiv && !collapseDiv.classList.contains('show') && window.bootstrap) {
                    bootstrap.Collapse.getOrCreateInstance(collapseDiv, { toggle: false }).show();
                }

                const title = btn.getAttribute('data-note-title') || '';
                const section = btn.getAttribute('data-note-section') || '';
                document.getElementById('readerSectionBadge').textContent = section;
                document.getElementById('readerTitle').textContent = title;

                const mdText = rawEl.value || '';
                const contentEl = document.getElementById('readerContent');
                if (window.marked) {
                    const rendered = marked.parse(mdText);
                    contentEl.innerHTML = window.DOMPurify ? DOMPurify.sanitize(rendered) : rendered;
                    enhanceCodeAndDiagrams(contentEl);
                } else {
                    const pre = document.createElement('pre');
                    pre.textContent = mdText;
                    contentEl.innerHTML = '';
                    contentEl.appendChild(pre);
                }

                const idx = noteButtons.indexOf(btn);
                document.getElementById('prevNoteBtn').disabled = (idx <= 0);
                document.getElementById('nextNoteBtn').disabled = (idx >= noteButtons.length - 1);
                document.getElementById('notePositionLabel').textContent = 'Topic ' + (idx + 1) + ' of ' + noteButtons.length;

                updateProgressUI();

                // Smoothly scroll reader into view on smaller screens
                if (window.innerWidth < 992) {
                    document.getElementById('noteReaderCard').scrollIntoView({ behavior: 'smooth', block: 'start' });
                }
            };

            window.navigateNote = function (delta) {
                if (!currentNoteId) return;
                const currentIdx = noteButtons.findIndex(function (b) { return b.getAttribute('data-note-id') === currentNoteId; });
                const targetIdx = currentIdx + delta;
                if (targetIdx >= 0 && targetIdx < noteButtons.length) {
                    window.openNote(noteButtons[targetIdx].getAttribute('data-note-id'));
                }
            };

            window.toggleCurrentComplete = function () {
                if (!currentNoteId) return;
                const completed = getCompletedSet();
                if (completed.has(currentNoteId)) {
                    completed.delete(currentNoteId);
                } else {
                    completed.add(currentNoteId);
                }
                saveCompletedSet(completed);
                updateProgressUI();
            };

            window.downloadCurrentNote = function () {
                if (!currentNoteId) return;
                const rawEl = document.getElementById('note-raw-' + currentNoteId);
                const btn = document.getElementById('note-btn-' + currentNoteId);
                if (!rawEl || !btn) return;
                const title = (btn.getAttribute('data-note-title') || 'note').replace(/[^a-zA-Z0-9_-]+/g, '_');
                const blob = new Blob([rawEl.value || ''], { type: 'text/markdown;charset=utf-8' });
                const url = URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = title + '.md';
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
                URL.revokeObjectURL(url);
            };

            window.filterCourseNotes = function () {
                const q = (document.getElementById('noteSearchInput').value || '').trim().toLowerCase();
                let visibleTotal = 0;

                document.querySelectorAll('.note-section-item').forEach(function (secItem) {
                    const buttons = secItem.querySelectorAll('.note-item-btn');
                    let sectionVisible = 0;
                    buttons.forEach(function (b) {
                        const text = b.getAttribute('data-search-text') || '';
                        const match = !q || text.indexOf(q) !== -1;
                        b.style.display = match ? '' : 'none';
                        if (match) {
                            sectionVisible++;
                            visibleTotal++;
                        }
                    });
                    secItem.style.display = sectionVisible > 0 ? '' : 'none';
                    const badge = secItem.querySelector('.section-count-badge');
                    if (badge) badge.textContent = sectionVisible;

                    if (q && sectionVisible > 0 && window.bootstrap) {
                        const collapseDiv = secItem.querySelector('.accordion-collapse');
                        if (collapseDiv) {
                            bootstrap.Collapse.getOrCreateInstance(collapseDiv, { toggle: false }).show();
                        }
                    }
                });

                const noMatches = document.getElementById('noNoteMatches');
                if (noMatches) noMatches.classList.toggle('d-none', visibleTotal > 0);
            };

            window.toggleAllSections = function () {
                allExpanded = !allExpanded;
                document.querySelectorAll('#notesAccordion .accordion-collapse').forEach(function (el) {
                    if (!window.bootstrap) return;
                    const inst = bootstrap.Collapse.getOrCreateInstance(el, { toggle: false });
                    if (allExpanded) inst.show();
                    else inst.hide();
                });
                const lbl = document.getElementById('toggleAllLabel');
                if (lbl) lbl.textContent = allExpanded ? 'Collapse All' : 'Expand All';
            };

            // Initialize first note right away
            updateProgressUI();
            window.openNote(noteButtons[0].getAttribute('data-note-id'));
        })();

        // ── Interview Q&A Explorer (independent progress tracker & reader) ──
        window.iqExplorer = (function () {
            const storageKey = 'lms_interview_practiced_${course.id}';
            const buttons = Array.prototype.slice.call(document.querySelectorAll('.iq-item-btn'));
            let currentId = null;
            let allExpanded = true;

            function getSet() {
                try {
                    const s = JSON.parse(localStorage.getItem(storageKey) || '[]');
                    return new Set(Array.isArray(s) ? s.map(String) : []);
                } catch (e) { return new Set(); }
            }

            function saveSet(setObj) {
                try { localStorage.setItem(storageKey, JSON.stringify(Array.from(setObj))); } catch (e) {}
            }

            function updateProgress() {
                const done = getSet();
                let count = 0;
                buttons.forEach(function (b) {
                    const id = b.getAttribute('data-note-id');
                    if (done.has(id)) { b.classList.add('completed'); count++; }
                    else { b.classList.remove('completed'); }
                });
                const total = buttons.length;
                const pct = total > 0 ? Math.round((count * 100) / total) : 0;
                const lbl = document.getElementById('iqProgressLabel');
                const bar = document.getElementById('iqProgressBar');
                if (lbl) lbl.textContent = count + ' / ' + total + ' (' + pct + '%)';
                if (bar) bar.style.width = pct + '%';

                const markBtn = document.getElementById('iqMarkCompleteBtn');
                if (markBtn && currentId) {
                    if (done.has(currentId)) {
                        markBtn.classList.remove('btn-outline-success');
                        markBtn.classList.add('btn-success');
                        markBtn.innerHTML = '<i class="bi bi-check2-all me-1"></i>Practiced';
                    } else {
                        markBtn.classList.remove('btn-success');
                        markBtn.classList.add('btn-outline-success');
                        markBtn.innerHTML = '<i class="bi bi-check2-circle me-1"></i>Mark Practiced';
                    }
                }
            }

            function enhance(container) {
                container.querySelectorAll('pre').forEach(function (preEl) {
                    if (preEl.parentElement && preEl.parentElement.classList.contains('code-block-wrapper')) return;
                    const wrap = document.createElement('div');
                    wrap.className = 'code-block-wrapper';
                    preEl.parentElement.insertBefore(wrap, preEl);
                    wrap.appendChild(preEl);

                    const btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'copy-code-btn';
                    btn.innerHTML = '<i class="bi bi-clipboard me-1"></i>Copy';
                    btn.addEventListener('click', function () {
                        const txt = preEl.innerText || '';
                        if (navigator.clipboard && navigator.clipboard.writeText) {
                            navigator.clipboard.writeText(txt).then(function () {
                                btn.innerHTML = '<i class="bi bi-check2 me-1"></i>Copied';
                                setTimeout(function () { btn.innerHTML = '<i class="bi bi-clipboard me-1"></i>Copy'; }, 1500);
                            });
                        }
                    });
                    wrap.appendChild(btn);
                });

                container.querySelectorAll('blockquote').forEach(function (bq) {
                    const txt = (bq.textContent || '').trim();
                    if (txt.indexOf('[!WARNING]') === 0 || txt.indexOf('[!CAUTION]') === 0) bq.classList.add('alert-warning');
                    else if (txt.indexOf('[!TIP]') === 0) bq.classList.add('alert-tip');
                    else if (txt.indexOf('[!IMPORTANT]') === 0) bq.classList.add('alert-important');
                    bq.innerHTML = bq.innerHTML.replace(/\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*/g, '<strong>$1:</strong> ');
                });
            }

            function open(id) {
                const btn = document.getElementById('iq-btn-' + id);
                const rawEl = document.getElementById('iq-raw-' + id);
                if (!btn || !rawEl) return;

                currentId = String(id);
                buttons.forEach(function (b) { b.classList.remove('active'); });
                btn.classList.add('active');

                const col = btn.closest('.accordion-collapse');
                if (col && !col.classList.contains('show') && window.bootstrap) {
                    bootstrap.Collapse.getOrCreateInstance(col, { toggle: false }).show();
                }

                document.getElementById('iqSectionBadge').textContent = btn.getAttribute('data-note-section') || '';
                document.getElementById('iqTitle').textContent = btn.getAttribute('data-note-title') || '';

                const mdText = rawEl.value || '';
                const contentEl = document.getElementById('iqContent');
                if (window.marked) {
                    const rendered = marked.parse(mdText);
                    contentEl.innerHTML = window.DOMPurify ? DOMPurify.sanitize(rendered) : rendered;
                    enhance(contentEl);
                } else {
                    const pre = document.createElement('pre');
                    pre.textContent = mdText;
                    contentEl.innerHTML = '';
                    contentEl.appendChild(pre);
                }

                const idx = buttons.indexOf(btn);
                document.getElementById('iqPrevBtn').disabled = (idx <= 0);
                document.getElementById('iqNextBtn').disabled = (idx >= buttons.length - 1);
                document.getElementById('iqPositionLabel').textContent = 'Set ' + (idx + 1) + ' of ' + buttons.length;
                updateProgress();

                if (window.innerWidth < 992) {
                    document.getElementById('iqReaderCard').scrollIntoView({ behavior: 'smooth', block: 'start' });
                }
            }

            if (buttons.length > 0) {
                updateProgress();
                open(buttons[0].getAttribute('data-note-id'));
            }

            return {
                open: open,
                navigate: function (delta) {
                    if (!currentId) return;
                    const idx = buttons.findIndex(function (b) { return b.getAttribute('data-note-id') === currentId; });
                    const target = idx + delta;
                    if (target >= 0 && target < buttons.length) open(buttons[target].getAttribute('data-note-id'));
                },
                toggleComplete: function () {
                    if (!currentId) return;
                    const s = getSet();
                    if (s.has(currentId)) s.delete(currentId); else s.add(currentId);
                    saveSet(s);
                    updateProgress();
                },
                download: function () {
                    if (!currentId) return;
                    const rawEl = document.getElementById('iq-raw-' + currentId);
                    const btn = document.getElementById('iq-btn-' + currentId);
                    if (!rawEl || !btn) return;
                    const title = (btn.getAttribute('data-note-title') || 'interview_qa').replace(/[^a-zA-Z0-9_-]+/g, '_');
                    const blob = new Blob([rawEl.value || ''], { type: 'text/markdown;charset=utf-8' });
                    const url = URL.createObjectURL(blob);
                    const a = document.createElement('a');
                    a.href = url; a.download = title + '.md';
                    document.body.appendChild(a); a.click(); document.body.removeChild(a);
                    URL.revokeObjectURL(url);
                },
                filter: function () {
                    const q = (document.getElementById('iqSearchInput').value || '').trim().toLowerCase();
                    let visible = 0;
                    document.querySelectorAll('.iq-section-item').forEach(function (sec) {
                        const secBtns = sec.querySelectorAll('.iq-item-btn');
                        let secVisible = 0;
                        secBtns.forEach(function (b) {
                            const match = !q || (b.getAttribute('data-search-text') || '').indexOf(q) !== -1;
                            b.style.display = match ? '' : 'none';
                            if (match) { secVisible++; visible++; }
                        });
                        sec.style.display = secVisible > 0 ? '' : 'none';
                        const badge = sec.querySelector('.section-count-badge');
                        if (badge) badge.textContent = secVisible;
                    });
                    const nm = document.getElementById('iqNoMatches');
                    if (nm) nm.classList.toggle('d-none', visible > 0);
                },
                toggleAll: function () {
                    allExpanded = !allExpanded;
                    document.querySelectorAll('#iqAccordion .accordion-collapse').forEach(function (el) {
                        if (!window.bootstrap) return;
                        const inst = bootstrap.Collapse.getOrCreateInstance(el, { toggle: false });
                        if (allExpanded) inst.show(); else inst.hide();
                    });
                    const lbl = document.getElementById('iqToggleAllLabel');
                    if (lbl) lbl.textContent = allExpanded ? 'Collapse All' : 'Expand All';
                }
            };
        })();
    </script>
</body>
</html>
