// Online Examination System Theme Switcher Code
document.addEventListener("DOMContentLoaded", () => {
    const themeToggleButton = document.getElementById("theme-toggle");
    
    // Check local storage for theme selection, default to dark
    const currentTheme = localStorage.getItem("theme") || "dark";
    document.documentElement.setAttribute("data-theme", currentTheme);
    updateThemeIcon(currentTheme);

    if (themeToggleButton) {
        themeToggleButton.addEventListener("click", () => {
            let theme = document.documentElement.getAttribute("data-theme");
            let targetTheme = "light";
            
            if (theme === "light") {
                targetTheme = "dark";
            }
            
            document.documentElement.setAttribute("data-theme", targetTheme);
            localStorage.setItem("theme", targetTheme);
            updateThemeIcon(targetTheme);
        });
    }

    function updateThemeIcon(theme) {
        if (!themeToggleButton) return;
        const icon = themeToggleButton.querySelector("i");
        if (!icon) return;
        
        if (theme === "dark") {
            icon.className = "bi bi-sun-fill text-warning";
        } else {
            icon.className = "bi bi-moon-fill text-primary";
        }
    }
});
