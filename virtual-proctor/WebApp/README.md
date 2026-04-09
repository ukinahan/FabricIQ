# Frontend Application – Setup Guide

## 1. Project Overview

This is a pre-built frontend application. It communicates with a backend service via a configurable API endpoint.

The backend URL is defined in:

```
window.config = {
  COPILOT_API: "https://your-api-url"
};
```

---

## 2. Configure API Endpoint

Before using the application, you **must update the API URL** to point to your backend.

### File to Edit

Open the following file in the project:

```
/config.js   (or the file where window.config is defined)
```

### Update This Line

Replace:

```
window.config = {
  COPILOT_API: "https://myendpoint"
};
```

With your own backend URL:

```
window.config = {
  COPILOT_API: "https://your-backend-url"
};
```

---

## 3. How to Run the App

### Option 1: Open directly in browser

If this is a static build:

```
dist/index.html
```

Just double-click or open it in a browser.

### Option 2: Run using a local server (recommended)

Using VS Code Live Server or any static server:

Example:

```
npx serve dist
```

---

## 4. Folder Structure

```
dist/
 ├── index.html
 ├── assets/
 ├── config.js   <-- update API URL here
```

---

## 5. Important Notes

* Do not change other files in the build.
* Only modify the API URL inside `window.config`.
* Make sure your backend allows CORS requests from your frontend domain.

---

## 6. Example Configuration

```
window.config = {
  COPILOT_API: "https://api.company.com"
};
```

---

## 7. Troubleshooting

### App loads but API calls fail

* Verify API URL is correct
* Ensure backend is running
* Check browser console for CORS errors

```
F12 → Console → Network tab
```
