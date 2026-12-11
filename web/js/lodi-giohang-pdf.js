(function () {
    'use strict';

    var WIDTH = 740, HEIGHT = 680;
    var FONT = {
        classic: { weight: '700', family: 'Arial, "Segoe UI", sans-serif', spacing: 2 },
        block: { weight: '900', family: 'Impact, "Arial Black", sans-serif', spacing: 1 },
        modern: { weight: '500', family: 'Arial, "Segoe UI", sans-serif', spacing: 3 },
        serif: { weight: '700', family: '"Playfair Display", Georgia, "Times New Roman", serif', spacing: 2 }
    };

    function canvas() {
        var result = document.createElement('canvas');
        result.width = WIDTH;
        result.height = HEIGHT;
        return result;
    }

    function drawShirtShape(ctx) {
        ctx.beginPath();
        ctx.moveTo(280, 0);
        ctx.quadraticCurveTo(370, 70, 460, 0);
        ctx.lineTo(600, 30);
        ctx.lineTo(740, 170);
        ctx.lineTo(670, 240);
        ctx.lineTo(570, 160);
        ctx.lineTo(570, 440);
        ctx.lineTo(170, 440);
        ctx.lineTo(170, 160);
        ctx.lineTo(70, 240);
        ctx.lineTo(0, 170);
        ctx.lineTo(140, 30);
        ctx.closePath();
    }

    function setFont(ctx, style, size) {
        var font = FONT[style] || FONT.block;
        ctx.font = font.weight + ' ' + size + 'px ' + font.family;
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        if ('letterSpacing' in ctx) {
            ctx.letterSpacing = font.spacing + 'px';
        }
    }

    function fitText(ctx, text, style, startSize, maxWidth) {
        var size = startSize;
        setFont(ctx, style, size);
        while (ctx.measureText(text).width > maxWidth && size > 12) {
            size -= 2;
            setFont(ctx, style, size);
        }
    }

    function drawPrint(ctx, values, side) {
        var color = values.color;
        if (side === 'front') {
            var clubName = values.clubName.trim();
            if (clubName) {
                ctx.fillStyle = color;
                fitText(ctx, clubName.toUpperCase(), values.font, 50, 260);
                ctx.fillText(clubName.toUpperCase(), WIDTH / 2, 190);
            }
            return;
        }

        var name = values.name.trim().toUpperCase();
        var number = values.number.trim();
        if (!name && !number) {
            return;
        }

        ctx.fillStyle = color;
        if (name) {
            fitText(ctx, name, values.font, 76, 350);
            ctx.fillText(name, WIDTH / 2, number ? 150 : 220);
        }
        if (number) {
            fitText(ctx, number, values.font, 360, 350);
            ctx.fillText(number, WIDTH / 2, name ? 380 : 230);
        }
    }

    function createPrintCanvas(values, side) {
        var result = canvas();
        drawPrint(result.getContext('2d'), values, side);
        return result;
    }

    function createMockupCanvas(values, side) {
        var result = canvas();
        var ctx = result.getContext('2d');
        var shirt = /^#[0-9a-f]{6}$/i.test(values.color)
                && luminance(values.color) > 0.58 ? '#111111'
                : (values.color ? '#F5F5F5' : '#C8102E');

        ctx.fillStyle = '#F7F5EF';
        ctx.fillRect(0, 0, WIDTH, HEIGHT);
        ctx.save();
        drawShirtShape(ctx);
        ctx.clip();
        ctx.fillStyle = shirt;
        ctx.fillRect(0, 0, WIDTH, HEIGHT);
        ctx.fillStyle = 'rgba(0,0,0,0.06)';
        for (var x = 0; x < WIDTH; x += 56) {
            ctx.fillRect(x, 0, 28, HEIGHT);
        }
        drawPrint(ctx, values, side);
        ctx.restore();

        ctx.save();
        drawShirtShape(ctx);
        ctx.strokeStyle = shirt === '#F5F5F5' ? '#777777' : 'rgba(0,0,0,0.3)';
        ctx.lineWidth = 3;
        ctx.stroke();
        ctx.restore();

        ctx.beginPath();
        ctx.lineCap = 'round';
        ctx.strokeStyle = shirt === '#F5F5F5' ? '#222222' : '#E4C66A';
        ctx.lineWidth = 24;
        ctx.moveTo(280, 0);
        ctx.quadraticCurveTo(WIDTH / 2, side === 'front' ? 70 : 20, 460, 0);
        ctx.stroke();
        return result;
    }

    function luminance(hex) {
        var value = parseInt(hex.slice(1), 16);
        var r = value >> 16;
        var g = (value >> 8) & 255;
        var b = value & 255;
        return (0.299 * r + 0.587 * g + 0.114 * b) / 255;
    }

    function fitHeaderText(ctx, text, weight, size, maxWidth) {
        ctx.font = weight + ' ' + size + 'px Inter, Arial, sans-serif';
        while (ctx.measureText(text).width > maxWidth && size > 18) {
            size -= 2;
            ctx.font = weight + ' ' + size + 'px Inter, Arial, sans-serif';
        }
    }

    function createHeaderCanvas(title, productTitle) {
        var result = document.createElement('canvas');
        result.width = 1100;
        result.height = 180;
        var ctx = result.getContext('2d');
        ctx.fillStyle = '#FFFFFF';
        ctx.fillRect(0, 0, result.width, result.height);
        ctx.fillStyle = '#191919';
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';

        fitHeaderText(ctx, title, '700', 48, 1060);
        ctx.fillText(title, result.width / 2, 55);
        fitHeaderText(ctx, productTitle, '400', 30, 1060);
        ctx.fillText(productTitle, result.width / 2, 128);
        return result;
    }

    function getValues(form) {
        var selected = form.querySelector('input[name="mathietke"]:checked');
        if (!selected) {
            var selectionError = new Error('Vui lòng chọn kiểu in trước khi xuất PDF.');
            selectionError.name = 'ValidationError';
            throw selectionError;
        }
        var color = selected.getAttribute('data-mau') || '#FFFFFF';
        if (!/^#[0-9a-f]{6}$/i.test(color)) {
            var colorError = new Error('Màu in không hợp lệ.');
            colorError.name = 'ValidationError';
            throw colorError;
        }
        var name = (form.querySelector('.in-ten').value || '').trim();
        var number = (form.querySelector('.in-so').value || '').trim();
        var clubName = (form.querySelector('.in-clb-yeu-cau').value || '').trim();
        if (!name && !number && !clubName) {
            var contentError = new Error('Hãy nhập tên CLB, tên cầu thủ hoặc số áo trước khi xuất PDF.');
            contentError.name = 'ValidationError';
            throw contentError;
        }
        var productRow = form.closest('tr').previousElementSibling;
        return {
            name: name,
            number: number,
            clubName: clubName,
            color: color,
            font: selected.getAttribute('data-font') || 'block',
            title: productRow.querySelector('td:nth-child(2) b').textContent.trim() || 'Áo thiết kế'
        };
    }

    function safeFileName(name) {
        var normalized = name.normalize('NFD').replace(/[\u0300-\u036f]/g, '');
        return normalized.replace(/[^A-Za-z0-9]+/g, '-').replace(/^-+|-+$/g, '').toLowerCase() || 'thiet-ke-ao';
    }

    async function exportPdf(form, button) {
        var status = form.querySelector('.in-pdf-status');
        if (!window.jspdf || !window.jspdf.jsPDF) {
            status.textContent = 'Không tải được thư viện PDF. Vui lòng tải lại trang và thử lại.';
            status.className = 'in-pdf-status error';
            return;
        }

        button.disabled = true;
        button.textContent = 'Đang xuất PDF...';
        status.textContent = 'Đang xuất PDF...';
        status.className = 'in-pdf-status';

        try {
            var values = getValues(form);
            if (document.fonts && document.fonts.load) {
                await Promise.all([
                    document.fonts.load('700 48px Inter', 'Mockup áo - Mặt trước'),
                    document.fonts.load('400 30px Inter', values.title)
                ]);
            }
            if (document.fonts && document.fonts.ready) {
                await document.fonts.ready;
            }
            var pages = [
                { title: 'Mockup áo - Mặt trước', canvas: createMockupCanvas(values, 'front') },
                { title: 'Mockup áo - Mặt sau', canvas: createMockupCanvas(values, 'back') },
                { title: 'Hình in thực tế - Mặt trước', canvas: createPrintCanvas(values, 'front') },
                { title: 'Hình in thực tế - Mặt sau', canvas: createPrintCanvas(values, 'back') }
            ];
            var pdf = new window.jspdf.jsPDF({ orientation: 'portrait', unit: 'mm', format: 'a4', compress: true });

            pages.forEach(function (page, index) {
                if (index > 0) {
                    pdf.addPage();
                }
                var header = createHeaderCanvas(page.title, values.title);
                pdf.addImage(header.toDataURL('image/png'), 'PNG', 15, 3, 180, 30);
                pdf.addImage(page.canvas.toDataURL('image/png'), 'PNG', 25, 35, 160, 147);
            });

            pdf.save(safeFileName(values.title) + '-thiet-ke-in.pdf');
            status.textContent = 'Đã xuất PDF thành công.';
        } catch (error) {
            if (error.name !== 'ValidationError') {
                console.error('Không thể xuất PDF thiết kế áo:', error);
            }
            status.textContent = error && error.message
                    ? error.message
                    : 'Xuất PDF thất bại. Vui lòng thử lại.';
            status.className = 'in-pdf-status error';
        } finally {
            button.disabled = false;
            button.textContent = 'Xuất PDF';
        }
    }

    document.addEventListener('click', function (event) {
        var button = event.target.closest('.js-export-print-pdf');
        if (!button) {
            return;
        }
        var form = button.closest('form.in-box');
        if (form) {
            exportPdf(form, button);
        }
    });
})();
