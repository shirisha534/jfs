/**
 * Main application client-side script for Smart Queue System.
 * Handles password toggling, form validation, and alert timeouts.
 */

document.addEventListener("DOMContentLoaded", function () {

    // 1. Password Visibility Toggle
    const toggleButtons = document.querySelectorAll(".password-toggle-btn");
    toggleButtons.forEach(button => {
        button.addEventListener("click", function () {
            const targetId = this.getAttribute("data-target");
            const targetInput = document.getElementById(targetId);
            const icon = this.querySelector("i");

            if (targetInput) {
                if (targetInput.type === "password") {
                    targetInput.type = "text";
                    if (icon) {
                        icon.classList.remove("fa-eye");
                        icon.classList.add("fa-eye-slash");
                    }
                } else {
                    targetInput.type = "password";
                    if (icon) {
                        icon.classList.remove("fa-eye-slash");
                        icon.classList.add("fa-eye");
                    }
                }
            }
        });
    });

    // 2. Auto-dismiss Alert banners after 5 seconds
    const autoAlerts = document.querySelectorAll(".alert-dismissible");
    autoAlerts.forEach(alert => {
        setTimeout(() => {
            try {
                if (typeof bootstrap !== 'undefined' && bootstrap.Alert) {
                    const bsAlert = new bootstrap.Alert(alert);
                    bsAlert.close();
                } else {
                    alert.style.transition = "opacity 0.5s ease";
                    alert.style.opacity = "0";
                    setTimeout(() => alert.remove(), 500);
                }
            } catch (e) {
                // Ignore if already dismissed
            }
        }, 5000);
    });

    // 3. Client-side Form Validation for Registration
    const registerForm = document.getElementById("registerForm");
    if (registerForm) {
        registerForm.addEventListener("submit", function (e) {
            const pwd = document.getElementById("password").value;
            const confirmPwd = document.getElementById("confirmPassword").value;
            const errorDiv = document.getElementById("clientValidationMsg");

            if (pwd.length < 6) {
                e.preventDefault();
                showClientError(errorDiv, "Password must be at least 6 characters in length.");
                return;
            }

            if (pwd !== confirmPwd) {
                e.preventDefault();
                showClientError(errorDiv, "Passwords do not match. Please re-enter.");
                return;
            }
        });
    }

    function showClientError(container, message) {
        if (!container) return;
        container.textContent = message;
        container.classList.remove("d-none");
    }
});

/**
 * Global helper for action confirmations.
 */
function confirmAction(message) {
    return confirm(message || "Are you sure you wish to proceed with this action?");
}
