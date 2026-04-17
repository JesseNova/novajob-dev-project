console.log('test')

function toggleSidebar() {
  const sidebar = document.getElementById('sidebar');
  sidebar.classList.toggle('active');
}


window.addEventListener("message", function(event) {
    if (event.data.action === "opentablet") {
        document.body.style.display = "flex";
    }
});

document.addEventListener("keydown", function (e) {
    if (e.key === "Escape") {
        fetch(`https://${GetParentResourceName()}/closeTablet`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({})
        });
        document.body.style.display = "none";
    }
});


function startJob() {
    fetch(`https://${GetParentResourceName()}/buttonClick`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            action: 'startJob'
        })
    });
}

function stopJob() {
    console.log("stopped")
    fetch(`https://${GetParentResourceName()}/buttonClick`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            action: 'stopJob'
        })
    });
}

function openApp(appId) {
  document.getElementById("home-screen").style.display = "none";

  const appWindows = document.querySelectorAll(".app-window");
  appWindows.forEach(win => win.style.display = "none");

  document.getElementById(appId).style.display = "flex";
}

function goHome() {
  document.getElementById("home-screen").style.display = "flex";

  const appWindows = document.querySelectorAll(".app-window");
  appWindows.forEach(win => win.style.display = "none");
}
