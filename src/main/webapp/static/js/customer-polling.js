/**
 * Customer Real-Time Queue Polling Script
 * Refreshes active token metrics, queue position, and wait-time every 3 seconds.
 */

(function () {
    const POLLING_INTERVAL_MS = 3000;
    let pollingTimer = null;
    let previousStatus = null;

    function pollCustomerQueue() {
        const contextPath = window.APP_CONTEXT_PATH || "";
        const apiUrl = contextPath + "/api/queue-status?mode=customer";

        fetch(apiUrl, { cache: "no-store" })
            .then(response => {
                if (!response.ok) {
                    throw new Error("Network response was not ok");
                }
                return response.json();
            })
            .then(data => {
                updateCustomerUI(data);
            })
            .catch(err => {
                console.warn("[QueuePolling] Sync check failed:", err.message);
                updateSyncIndicator(false);
            });
    }

    function updateCustomerUI(data) {
        updateSyncIndicator(true);

        const activeCard = document.getElementById("activeTokenSection");
        const emptyState = document.getElementById("noTokenSection");

        if (!data || !data.hasActiveToken) {
            // If the token was just completed or cancelled
            if (previousStatus === "WAITING" || previousStatus === "SERVING") {
                // Reload dashboard to update tables and state cleanly
                window.location.reload();
                return;
            }
            if (activeCard) activeCard.classList.add("d-none");
            if (emptyState) emptyState.classList.remove("d-none");
            return;
        }

        if (activeCard) activeCard.classList.remove("d-none");
        if (emptyState) emptyState.classList.add("d-none");

        // 1. Update Token Number
        const tokenNumElem = document.getElementById("tokenNumberVal");
        if (tokenNumElem) tokenNumElem.textContent = data.tokenNumber || "--";

        // 2. Update Queue Position
        const queuePosElem = document.getElementById("queuePositionVal");
        if (queuePosElem) {
            if (data.status === "SERVING") {
                queuePosElem.textContent = "Counter";
            } else {
                queuePosElem.textContent = "#" + (data.queuePosition || 1);
            }
        }

        // 3. Update Customers Ahead
        const aheadElem = document.getElementById("customersAheadVal");
        if (aheadElem) {
            aheadElem.textContent = (data.status === "SERVING") ? "0" : (data.customersAhead !== undefined ? data.customersAhead : "0");
        }

        // 4. Update Wait Time
        const waitElem = document.getElementById("waitTimeVal");
        if (waitElem) {
            if (data.status === "SERVING") {
                waitElem.textContent = "Being Served Now";
            } else {
                const mins = data.estimatedWaitTimeMinutes || 0;
                waitElem.textContent = mins <= 1 ? "1 - 2 mins (Next)" : mins + " mins";
            }
        }

        // 5. Update Currently Serving
        const servingElem = document.getElementById("currentServingVal");
        if (servingElem) {
            servingElem.textContent = data.currentlyServing || "None (Idle)";
        }

        // 6. Update Status Badge
        const badgeElem = document.getElementById("tokenStatusBadge");
        if (badgeElem) {
            badgeElem.className = "badge-status";
            if (data.status === "SERVING") {
                badgeElem.classList.add("badge-serving");
                badgeElem.innerHTML = '<i class="fa-solid fa-bullhorn"></i> SERVING NOW';
            } else if (data.status === "WAITING") {
                badgeElem.classList.add("badge-waiting");
                badgeElem.innerHTML = '<i class="fa-regular fa-clock"></i> WAITING';
            } else {
                badgeElem.classList.add("badge-completed");
                badgeElem.innerHTML = '<i class="fa-solid fa-check"></i> ' + data.status;
            }
        }

        // 7. Check status change to SERVING notification
        if (previousStatus === "WAITING" && data.status === "SERVING") {
            showServingAlert(data.tokenNumber);
        }

        previousStatus = data.status;
    }

    function showServingAlert(tokenNumber) {
        const alertBox = document.getElementById("servingCalloutAlert");
        if (alertBox) {
            alertBox.classList.remove("d-none");
            alertBox.scrollIntoView({ behavior: "smooth", block: "center" });
        } else {
            alert("Turn Alert! Your Token " + tokenNumber + " is now being called to the service counter!");
        }
    }

    function updateSyncIndicator(isOnline) {
        const dot = document.getElementById("syncIndicatorDot");
        const text = document.getElementById("syncIndicatorText");
        const time = document.getElementById("syncIndicatorTime");

        if (dot && text) {
            if (isOnline) {
                dot.style.backgroundColor = "#10b981";
                text.textContent = "Live Connected";
                if (time) {
                    const now = new Date();
                    time.textContent = now.toLocaleTimeString();
                }
            } else {
                dot.style.backgroundColor = "#f59e0b";
                text.textContent = "Reconnecting...";
            }
        }
    }

    document.addEventListener("DOMContentLoaded", function () {
        // Run immediately then every interval
        pollCustomerQueue();
        pollingTimer = setInterval(pollCustomerQueue, POLLING_INTERVAL_MS);
    });

    window.addEventListener("beforeunload", function () {
        if (pollingTimer) {
            clearInterval(pollingTimer);
        }
    });
})();
