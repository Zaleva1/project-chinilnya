const orders = [
  {"order_id": 25, "received_at": "2026-11-25T10:00:00+03:00", "full_name": "Денис Котов", "phone": "+70000000005", "device_type": "Ноутбук", "brand": "HP", "status": "Принят", "customer_id": 5, "employee_id": 5},
  {"order_id": 24, "received_at": "2026-11-24T10:00:00+03:00", "full_name": "Мария Орлова", "phone": "+70000000004", "device_type": "Ноутбук", "brand": "Acer", "status": "Диагностика", "customer_id": 4, "employee_id": 4},
  {"order_id": 23, "received_at": "2026-11-23T10:00:00+03:00", "full_name": "Алексей Волков", "phone": "+70000000003", "device_type": "Ноутбук", "brand": "Dell", "status": "Отменён", "customer_id": 3, "employee_id": 3},
  {"order_id": 22, "received_at": "2026-11-22T10:00:00+03:00", "full_name": "Анна Лукина", "phone": "+70000000002", "device_type": "Ноутбук", "brand": "Asus", "status": "В работе", "customer_id": 2, "employee_id": 2},
  {"order_id": 21, "received_at": "2026-11-21T10:00:00+03:00", "full_name": "Иван Петров", "phone": "+70000000001", "device_type": "Ноутбук", "brand": "Lenovo", "status": "В работе", "customer_id": 1, "employee_id": 1},
  {"order_id": 20, "received_at": "2026-11-20T10:00:00+03:00", "full_name": "Лев Рябов", "phone": "+70000000020", "device_type": "Ноутбук", "brand": "HP", "status": "В работе", "customer_id": 20, "employee_id": 5},
  {"order_id": 19, "received_at": "2026-11-19T10:00:00+03:00", "full_name": "Роман Смирнов", "phone": "+70000000019", "device_type": "Ноутбук", "brand": "Acer", "status": "В работе", "customer_id": 19, "employee_id": 4},
  {"order_id": 18, "received_at": "2026-11-18T10:00:00+03:00", "full_name": "Инна Козлова", "phone": "+70000000018", "device_type": "Ноутбук", "brand": "Dell", "status": "Готов", "customer_id": 18, "employee_id": 3},
  {"order_id": 17, "received_at": "2026-11-17T10:00:00+03:00", "full_name": "Виктор Жуков", "phone": "+70000000017", "device_type": "Ноутбук", "brand": "Asus", "status": "Готов", "customer_id": 17, "employee_id": 2},
  {"order_id": 16, "received_at": "2026-11-16T10:00:00+03:00", "full_name": "Вадим Морозов", "phone": "+70000000016", "device_type": "Ноутбук", "brand": "Lenovo", "status": "Готов", "customer_id": 16, "employee_id": 1}
];
const services = [
  {"service_id": 1, "service_name": "Замена клавиатуры", "base_price": 500.0},
  {"service_id": 2, "service_name": "Замена матрицы", "base_price": 750.0},
  {"service_id": 3, "service_name": "Замена вентилятора", "base_price": 1000.0},
  {"service_id": 4, "service_name": "Замена разъёма питания", "base_price": 1250.0},
  {"service_id": 5, "service_name": "Замена аккумулятора", "base_price": 1500.0},
  {"service_id": 6, "service_name": "Замена тачпада", "base_price": 500.0},
  {"service_id": 7, "service_name": "Замена шлейфа экрана", "base_price": 750.0},
  {"service_id": 8, "service_name": "Замена динамика", "base_price": 1000.0},
  {"service_id": 9, "service_name": "Замена микрофона", "base_price": 1250.0},
  {"service_id": 10, "service_name": "Замена камеры", "base_price": 1500.0},
  {"service_id": 11, "service_name": "Замена петли", "base_price": 500.0},
  {"service_id": 12, "service_name": "Замена крышки", "base_price": 750.0},
  {"service_id": 13, "service_name": "Замена платы питания", "base_price": 1000.0},
  {"service_id": 14, "service_name": "Замена антенны", "base_price": 1250.0},
  {"service_id": 15, "service_name": "Замена модуля Wi-Fi", "base_price": 1500.0},
  {"service_id": 16, "service_name": "Замена накопителя SSD", "base_price": 500.0},
  {"service_id": 17, "service_name": "Замена модуля памяти", "base_price": 750.0},
  {"service_id": 18, "service_name": "Замена радиатора", "base_price": 1000.0},
  {"service_id": 19, "service_name": "Замена кнопки питания", "base_price": 1250.0},
  {"service_id": 20, "service_name": "Замена порта USB", "base_price": 1500.0}
];
const items = [
  {"order_service_id": 1, "order_id": 21, "service_id": 1, "quantity": 1, "price": 500.0},
  {"order_service_id": 2, "order_id": 1, "service_id": 1, "quantity": 1, "price": 500.0},
  {"order_service_id": 3, "order_id": 22, "service_id": 2, "quantity": 1, "price": 750.0},
  {"order_service_id": 4, "order_id": 2, "service_id": 2, "quantity": 1, "price": 750.0},
  {"order_service_id": 5, "order_id": 3, "service_id": 3, "quantity": 1, "price": 1000.0},
  {"order_service_id": 6, "order_id": 4, "service_id": 4, "quantity": 1, "price": 1250.0},
  {"order_service_id": 7, "order_id": 5, "service_id": 5, "quantity": 1, "price": 1500.0},
  {"order_service_id": 8, "order_id": 6, "service_id": 6, "quantity": 1, "price": 500.0},
  {"order_service_id": 9, "order_id": 7, "service_id": 7, "quantity": 1, "price": 750.0},
  {"order_service_id": 10, "order_id": 8, "service_id": 8, "quantity": 1, "price": 1000.0},
  {"order_service_id": 11, "order_id": 9, "service_id": 9, "quantity": 1, "price": 1250.0},
  {"order_service_id": 12, "order_id": 10, "service_id": 10, "quantity": 1, "price": 1500.0},
  {"order_service_id": 13, "order_id": 11, "service_id": 11, "quantity": 1, "price": 500.0},
  {"order_service_id": 14, "order_id": 12, "service_id": 12, "quantity": 1, "price": 750.0},
  {"order_service_id": 15, "order_id": 13, "service_id": 13, "quantity": 1, "price": 1000.0},
  {"order_service_id": 16, "order_id": 14, "service_id": 14, "quantity": 1, "price": 1250.0},
  {"order_service_id": 17, "order_id": 15, "service_id": 15, "quantity": 1, "price": 1500.0},
  {"order_service_id": 18, "order_id": 16, "service_id": 16, "quantity": 1, "price": 500.0},
  {"order_service_id": 19, "order_id": 17, "service_id": 17, "quantity": 1, "price": 750.0},
  {"order_service_id": 20, "order_id": 18, "service_id": 18, "quantity": 1, "price": 1000.0},
  {"order_service_id": 21, "order_id": 19, "service_id": 19, "quantity": 1, "price": 1250.0},
  {"order_service_id": 22, "order_id": 20, "service_id": 20, "quantity": 1, "price": 1500.0}
];

const byId = id => document.getElementById(id);
const form = byId('repair');
const search = byId('search');
const service = byId('service');
const qty = byId('qty');
const diagnosis = byId('diagnosis');
const money = value => value.toLocaleString('ru-RU') + ' ₽';
const available = order => ['Принят', 'Диагностика'].includes(order.status);
const findService = () => services.find(s => s.service_id === Number(service.value));
let selected = 24;

function renderOrders() {
  const term = search.value.trim().toLowerCase();
  const matches = orders.filter(o =>
    [`№${o.order_id}`, o.full_name, o.phone, o.brand, o.device_type, o.status]
      .some(value => value.toLowerCase().includes(term)));
  byId('count').textContent = matches.length;
  byId('empty').hidden = matches.length !== 0;
  byId('clear').hidden = !search.value;
  byId('list').replaceChildren();
  for (const o of matches) {
    const row = document.createElement('label');
    row.className = 'row';
    const date = o.received_at.slice(0, 10).split('-').reverse().join('.');
    row.innerHTML = `
      <input type="radio" name="order" form="repair" value="${o.order_id}"
             aria-label="Заказ №${o.order_id}">
      <span>№${o.order_id}<small>${date}</small></span>
      <span>${o.full_name}<small>${o.phone}</small></span>
      <span>${o.brand}<small>${o.device_type}</small></span>
      <span class="badge" data-state="${o.status}">${o.status}</span>`;
    const radio = row.querySelector('input');
    radio.disabled = !available(o);
    radio.checked = selected === o.order_id;
    radio.onchange = () => {
      selected = o.order_id;
      diagnosis.value = '';
      service.value = '';
      qty.value = 1;
      clearError();
      updateForm();
    };
    byId('list').append(row);
  }
}

function updateForm() {
  const o = orders.find(o => o.order_id === selected);
  byId('selected').textContent = o
    ? `№${o.order_id} · ${o.brand} · ${o.full_name}`
    : orders.some(available) ? 'Выбери заказ в списке' : 'Все доступные заказы взяты в работу';
  const cost = findService()?.base_price * qty.valueAsNumber;
  byId('price').textContent = qty.validity.valid && Number.isFinite(cost) ? money(cost) : '—';
}

function clearError() {
  byId('error').textContent = '';
  form.querySelector('[aria-invalid]')?.removeAttribute('aria-invalid');
}

function fail(field, text) {
  field.after(byId('error'));
  byId('error').textContent = text;
  field.setAttribute('aria-invalid', 'true');
  field.setAttribute('aria-describedby', 'error');
  field.focus();
}

search.oninput = renderOrders;
byId('clear').onclick = () => {
  search.value = '';
  renderOrders();
  search.focus();
};
form.oninput = () => {
  clearError();
  updateForm();
};

form.onsubmit = event => {
  event.preventDefault();
  clearError();
  const order = orders.find(o => o.order_id === selected);
  const job = findService();
  const quantity = qty.valueAsNumber;
  const text = diagnosis.value.trim();
  if (!order || !available(order))
    return fail(byId('selected'), 'Выбери принятый заказ или заказ на диагностике.');
  if (!text) return fail(diagnosis, 'Укажи неисправность устройства.');
  if (!job) return fail(service, 'Выбери услугу из списка.');
  if (!Number.isInteger(quantity) || quantity < 1 || quantity > 2147483647)
    return fail(qty, 'Введи целое количество от 1 до 2 147 483 647.');
  if (items.some(i => i.order_id === selected && i.service_id === job.service_id))
    return fail(service, 'Услуга уже есть в заказе. Выбери другую.');

  // Все проверки пройдены. Меняем заказ и добавляем связанную позицию.
  const item = {
    order_service_id: Math.max(0, ...items.map(i => i.order_service_id)) + 1,
    order_id: selected, service_id: job.service_id, quantity, price: job.base_price
  };
  items.push(item);
  order.diagnosis = text;
  order.status = 'В работе';
  byId('result').textContent =
    `Заказ №${selected} в работе · ${order.full_name}. ${text}. ` +
    `Позиция №${item.order_service_id}: ${job.service_name} × ${quantity} · ${money(item.price * quantity)}`;
  selected = null;
  diagnosis.value = service.value = '';
  qty.value = 1;
  renderOrders();
  updateForm();
};
renderOrders();
updateForm();
