const http = require('http');
const fs = require('fs');

const sleep = (milliseconds) =>
  new Promise((resolve) => setTimeout(resolve, milliseconds));

const getJson = (url) =>
  new Promise((resolve, reject) => {
    http
      .get(url, (response) => {
        let body = '';
        response.on('data', (chunk) => (body += chunk));
        response.on('end', () => {
          try {
            resolve(JSON.parse(body));
          } catch (error) {
            reject(error);
          }
        });
      })
      .on('error', reject);
  });

(async () => {
  const tabs = await getJson('http://127.0.0.1:9222/json/list');
  const page = tabs.find((tab) => tab.type === 'page');
  if (!page) throw new Error('No inspectable page found');

  const socket = new WebSocket(page.webSocketDebuggerUrl);
  let sequence = 0;
  const pending = new Map();
  socket.onmessage = (event) => {
    const message = JSON.parse(event.data);
    if (message.id && pending.has(message.id)) {
      const { resolve, reject } = pending.get(message.id);
      pending.delete(message.id);
      message.error
        ? reject(new Error(message.error.message))
        : resolve(message.result);
    }
  };

  await new Promise((resolve, reject) => {
    socket.onopen = resolve;
    socket.onerror = reject;
  });

  const send = (method, params = {}) =>
    new Promise((resolve, reject) => {
      const id = ++sequence;
      pending.set(id, { resolve, reject });
      socket.send(JSON.stringify({ id, method, params }));
    });

  const captures = [
    [1440, 900, '/private/tmp/lembaran-real-1440x900.png'],
    [768, 900, '/private/tmp/lembaran-real-768x900.png'],
    [390, 844, '/private/tmp/lembaran-real-390x844.png'],
  ];

  await send('Page.reload', { ignoreCache: true });
  await sleep(8000);

  for (const [width, height, output] of captures) {
    await send('Emulation.setDeviceMetricsOverride', {
      width,
      height,
      deviceScaleFactor: 1,
      mobile: width < 600,
    });
    await send('Runtime.evaluate', { expression: 'window.scrollTo(0, 0)' });
    await sleep(3000);
    const result = await send('Page.captureScreenshot', {
      format: 'png',
      fromSurface: true,
      captureBeyondViewport: false,
    });
    fs.writeFileSync(output, Buffer.from(result.data, 'base64'));
    process.stdout.write(`${output}\n`);
  }

  socket.close();
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
