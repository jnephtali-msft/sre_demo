const appInsights = require("applicationinsights");
if (process.env.APPLICATIONINSIGHTS_CONNECTION_STRING) {
  appInsights.setup().setAutoCollectConsole(true, true).start();
}

const express = require("express");
const app = express();
const PORT = process.env.PORT || 8080;

app.get("/", (_req, res) => {
  res.send("sre-demo-app v1.2.0 - hello from Container Apps");
});

app.get("/healthz", (_req, res) => {
  res.status(200).json({ status: "ok", version: "1.2.0" });
});

app.get("/readyz", (_req, res) => {
  res.status(200).json({ ready: true });
});

app.listen(PORT, () => {
  console.log(`sre-demo-app listening on :${PORT}`);
});
