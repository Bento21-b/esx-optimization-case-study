// [ISSUE #4] Buggy NUI: no ESC handler, no button disable while selling, sends price from client!
const box = document.getElementById('box');
const itemsDiv = document.getElementById('items');

window.addEventListener('message', (e) => {
    if (e.data.action === 'open') {
        box.style.display = 'block';
        document.getElementById('title').textContent = e.data.zoneLabel;
        document.getElementById('stats').textContent = `ยอดขายสะสม: $${e.data.summary.totalEarned}`;
        itemsDiv.innerHTML = '';
        Object.entries(e.data.items).forEach(([key, meta]) => {
            const btn = document.createElement('button');
            btn.textContent = `ขาย ${meta.label} x1 ($${meta.price})`;
            btn.onclick = () => {
                fetch(`https://${GetParentResourceName()}/sellItem`, {
                    method: 'POST',
                    body: JSON.stringify({ item: key, amount: 1, price: meta.price })
                });
            };
            itemsDiv.appendChild(btn);
        });
    }
});

document.getElementById('close').onclick = () => {
    box.style.display = 'none';
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST', body: '{}' });
};
