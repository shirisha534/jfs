/**
 * Admin Queue Real-Time Polling Script
 * Refreshes queue metrics and active tokens count every 4 seconds.
 */

(function () {
    const POLLING_INTERVAL_MS = 4000;
    let pollingTimer = null;
    let lastActiveCount = null;

    function pollAdminQueue() {
        const contextPath = window.APP_CONTEXT_PATH || "";
        const serviceId = window.CURRENT_SERVICE_ID || "";
        const apiUrl = contextPath + "/api/queue-status?mode=admin" + (serviceId ? "&serviceId=" + encodeURIComponent(serviceId) : "");

        fetch(apiUrl, { cache: "no-store" })
            .then(response => {
                if (!response.ok) throw new Error("Sync failed");
                return response.json();
            })
            .then(data => {
                updateAdminUI(data);
            })
            .catch(err => {
                console.warn("[AdminPolling] Sync check failed:", err.message);
                updateIndicator(false);
            });
    }

    function updateAdminUI(data) {
        updateIndicator(true);

        if (!data || !data.stats) return;

        // Update Counter Cards
        setElemText("statTotalToday", data.stats.totalToday);
        setElemText("statWaitingToday", data.stats.waitingToday);
        setElemText("statServingToday", data.stats.servingToday);
        setElemText("statCompletedToday", data.stats.completedToday);
        setElemText("statCancelledToday", data.stats.cancelledToday);
        if (data.stats.avgServiceTime !== undefined) {
            setElemText("statAvgServiceTime", data.stats.avgServiceTime + "m");
        }

        // If the number of active queue items changed externally, refresh table smoothly
        if (lastActiveCount !== null && lastActiveCount !== data.activeCount) {
            // New token arrived or token changed state
            const syncAlert = document.getElementById("queueRefreshNotice");
            if (syncAlert) {
                syncAlert.classList.remove("d-none");
            }
        }
        lastActiveCount = data.activeCount;
    }

    function setElemText(id, text) {
        const el = document.getElementById(id);
        if (el && text !== undefined && text !== null) {
            el.textContent = text;
        }
    }

    function updateIndicator(isOnline) {
        const dot = document.getElementById("adminSyncDot");
        const label = document.getElementById("adminSyncLabel");
        if (dot && label) {
            if (isOnline) {
                dot.style.backgroundColor = "#10b981";
                label.textContent = "Live Synced (" + new Date().toLocaleTimeString() + ")";
            } else {
                dot.style.backgroundColor = "#f59e0b";
                label.textContent = "Reconnecting...";
            }
        }
    }

    document.addEventListener("DOMContentLoaded", function () {
        pollAdminQueue();
        pollingTimer = setInterval(pollAdminQueue, POLLING_INTERVAL_MS);
    });

    window.addEventListener("beforeunload", function () {
        if (pollingTimer) {
            clearInterval(pollingTimer);
        }
    });
})();
