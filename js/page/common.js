// alert("hi");z c
class FormValidator {
    constructor(form) {
        this.form = form; // Assigning the form dynamically
        this.validationRules = {
            "validate-email": this.validateEmail,
            "validate-number": this.validateNumber,
            "validate-required": this.validateRequired,
            "validate-name": this.validateName,
            "validate-address":this.validAddress,

            "validate-zipcode" :this.validzipcode
        };
        
        this.trimInitialValues();
        this.observeInputs();
        this.setupFormSubmission();
    }

    trimInput(input) {
        if (input && input.type !== "password" && typeof input.value === "string") {
            const trimmed = input.value.trim();
            if (trimmed !== input.value) {
                input.value = trimmed;
            }
        }
    }

    trimInitialValues() {
        this.form.querySelectorAll("input").forEach((input) => {
            this.trimInput(input);
        });
    }

    // Email Validation
    validateEmail(input) {
        const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return emailPattern.test(input.value.trim()) ? "" : "Invalid email format";
    }
    validAddress(input) {
        const addressPattern = /^[a-zA-Z0-9\s\,\''\-]+$/;
        return addressPattern.test(input.value.trim()) ? "" : "Invalid address format";
    }
    validateName(input) {
        const value = input.value.trim();
        const namePattern = /^[a-zA-Z]+(?:\s+[a-zA-Z]+)*$/;
        return value.length <= 60 && namePattern.test(value) ? "" : "Invalid name format";
    }

    // Number Validation
    validateNumber(input) {
        return /^\d+$/.test(input.value.trim()) ? "" : "Only numbers allowed";
    }
    validzipcode(input) {
        const zipcodePattern = /^[1-9][0-9]{5}$/;
        return zipcodePattern.test(input.value.trim()) ? "" : "Only numbers allowed";
    }

    // Required Field Validation
    validateRequired(input) {
        return input.value.trim() ? "" : "This field is required";
    }

    // Validate a single input
    validateInput(input) {
        let errorMessage = "";
        Object.keys(this.validationRules).forEach((rule) => {
            if (input.classList.contains(rule)) {
                let error = this.validationRules[rule](input);
                if (error) errorMessage = error; // Last error will be shown
            }
        });

        this.showError(input, errorMessage);
        this.toggleSubmitButton();
    }

    // Show error message
    showError(input, message) {
        let errorDiv = input.nextElementSibling;
        if (!errorDiv || !errorDiv.classList.contains("error-message")) {
            errorDiv = document.createElement("div");
            errorDiv.classList.add("error-message", "text-danger", "mt-1");
            input.parentNode.appendChild(errorDiv);
        }
        errorDiv.textContent = message;
    }

    // Toggle submit button based on validation
    toggleSubmitButton() {
        const allInputs = this.form.querySelectorAll("input");
        let isValid = true;

        allInputs.forEach((input) => {
            if (input.nextElementSibling && input.nextElementSibling.classList.contains("error-message") && input.nextElementSibling.textContent !== "") {
                isValid = false;
            }
        });

        const submitButton = this.form.querySelector("button[type='submit']");
        if (submitButton) {
            submitButton.disabled = !isValid;
        }
    }

    // Observe inputs for validation
    observeInputs() {
        this.form.addEventListener("input", (event) => {
            if (event.target.tagName === "INPUT") {
                this.validateInput(event.target);
            }
        });

        this.form.addEventListener("change", (event) => {
            if (event.target.tagName === "INPUT") {
                this.trimInput(event.target);
                this.validateInput(event.target);
            }
        });

        this.form.addEventListener("blur", (event) => {
            if (event.target.tagName === "INPUT") {
                this.trimInput(event.target);
                if (event.target.value !== "") {
                    this.validateInput(event.target);
                }
            }
        }, true);

        // MutationObserver for dynamically added inputs
        let observer = new MutationObserver((mutations) => {
            mutations.forEach((mutation) => {
                mutation.addedNodes.forEach((node) => {
                    if (node.tagName === "INPUT") {
                        this.trimInput(node);
                        this.validateInput(node);
                    }
                });
            });
        });

        observer.observe(this.form, { childList: true, subtree: true });
    }

    // Prevent form submission if validation fails
    setupFormSubmission() {
        this.form.addEventListener("submit", (event) => {
            let isValid = true;
            const allInputs = this.form.querySelectorAll("input");

            allInputs.forEach((input) => {
                this.trimInput(input);
                this.validateInput(input);
                if (input.parentNode.querySelector(".error-message") &&
                    input.parentNode.querySelector(".error-message").textContent !== "") {
                    isValid = false;
                }
            });

            if (!isValid) {
                event.preventDefault(); // Block form submission
                alert("Please fix validation errors before submitting.");
            }
        });
    }
}

// Apply validation to *all* forms automatically
document.addEventListener("DOMContentLoaded", () => {
    document.querySelectorAll("form").forEach((form) => {
        new FormValidator(form);
    });
});

