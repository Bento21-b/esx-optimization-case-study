(() => {
    'use strict';

    const box = document.getElementById('box');
    const titleEl = document.getElementById('title');
    const statsEl = document.getElementById('stats');
    const msgEl = document.getElementById('msg');
    const itemsDiv = document.getElementById('items');
    let isSubmitting = false;

    function updateStats(summary) {
        const earned = Number(summary?.totalEarned || 0).toLocaleString();
        const sold = Number(summary?.totalSold || 0).toLocaleString();
        statsEl.textContent = `ยอดขายสะสม: $${earned} (${sold} ชิ้น)`;
    }

    function closeUI() {
        box.style.display = 'none';
        fetch(`https://${GetParentResourceName()}/close`, { method: 'POST', body: '{}' }).catch(() => {});
    }

    async function sellItem(itemKey, btn) {
        if (isSubmitting) return;
        isSubmitting = true;
        btn.disabled = true;
        try {
            const resp = await fetch(`https://${GetParentResourceName()}/sellItem`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify({ item: itemKey, amount: 1 })
            });
            const res = await resp.json();
            msgEl.style.color = res.ok ? '#86efac' : '#fca5a5';
            msgEl.textContent = res.message || '';
            if (res.ok && res.summary) {
                updateStats(res.summary);
            }
        } catch {
            msgEl.style.color = '#fca5a5';
            msgEl.textContent = 'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้';
        } finally {
            isSubmitting = false;
            btn.disabled = false;
        }
    }

    window.addEventListener('message', (e) => {
        const data = e.data;
        if (!data) return;

        if (data.action === 'close') {
            box.style.display = 'none';
            return;
        }

        if (data.action === 'open') {
            box.style.display = 'block';
            msgEl.textContent = '';
            titleEl.textContent = data.zoneLabel || 'Market';
            updateStats(data.summary);

            itemsDiv.innerHTML = '';
            Object.entries(data.items || {}).forEach(([key, meta]) => {
                const row = document.createElement('div');
                row.className = 'row';

                const label = document.createElement('span');
                label.textContent = `${meta.label} ($${meta.price})`;

                const btn = document.createElement('button');
                btn.textContent = 'ขาย x1';
                btn.addEventListener('click', () => sellItem(key, btn));

                row.appendChild(label);
                row.appendChild(btn);
                itemsDiv.appendChild(row);
            });
        }
    });

    document.getElementById('close').addEventListener('click', closeUI);
    window.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && box.style.display === 'block') {
            closeUI();
        }
    });
})();
