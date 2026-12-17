<?php
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/models.php';

$currentUser = requireLogin();
$isAdmin = isAdmin($currentUser);
$pageTitle = 'Todo İşler';
$currentPath = 'pages/todos.php';

$todos = getTodos(array('include_done' => 1));
$users = getAllUsers(true);

// Filter processing
$filter = isset($_GET['filter']) ? $_GET['filter'] : 'my';
$filterUserId = isset($_GET['user_id']) ? $_GET['user_id'] : '';

$matches = function($todo) use ($currentUser, $filter, $filterUserId) {
    if ($filter === 'all') return true;
    if ($filter === 'user' && $filterUserId) {
        return $todo['assigned_to'] === $filterUserId || $todo['creator_id'] === $filterUserId;
    }
    // default: my tasks (assigned to me OR created by me)
    return $todo['assigned_to'] === $currentUser['id'] || $todo['creator_id'] === $currentUser['id'];
};

$filteredTodos = array();
foreach ($todos as $todo) {
    if ($matches($todo)) $filteredTodos[] = $todo;
}

$visibleIds = array();
foreach ($filteredTodos as $todo) $visibleIds[$todo['id']] = true;

// Map root tasks by id to include parents of visible subtasks
$rootById = array();
foreach ($todos as $todo) {
    if (empty($todo['parent_id'])) $rootById[$todo['id']] = $todo;
}

$children = array();
$roots = array();
$rootIds = array();
foreach ($filteredTodos as $todo) {
    if (!empty($todo['parent_id'])) {
        if (!isset($children[$todo['parent_id']])) $children[$todo['parent_id']] = array();
        $children[$todo['parent_id']][] = $todo;
    } else {
        $roots[] = $todo;
        $rootIds[$todo['id']] = true;
    }
}

// Include parent root when a visible subtask exists but root doesn't match (keeps hierarchy)
foreach ($todos as $todo) {
    if (empty($todo['parent_id'])) continue;
    if (isset($visibleIds[$todo['id']]) && isset($rootById[$todo['parent_id']])) {
        $root = $rootById[$todo['parent_id']];
        if (!isset($rootIds[$root['id']])) {
            $roots[] = $root;
            $rootIds[$root['id']] = true;
        }
    }
}

$statusLabels = array('TODO' => 'Bekliyor', 'IN_PROGRESS' => 'Devam Ediyor', 'DONE' => 'Tamamlandı', 'CANCELLED' => 'İptal Edildi');
$priorityLabels = array('LOW' => 'Düşük', 'NORMAL' => 'Normal', 'HIGH' => 'Yüksek');
$statusClasses = array(
    'TODO' => 'bg-slate-100 text-slate-700 dark:bg-slate-700 dark:text-slate-200',
    'IN_PROGRESS' => 'bg-blue-100 text-blue-700 dark:bg-blue-900/40 dark:text-blue-200',
    'DONE' => 'bg-emerald-100 text-emerald-700 dark:bg-emerald-900/40 dark:text-emerald-200',
    'CANCELLED' => 'bg-slate-200 text-slate-700 dark:bg-slate-700 dark:text-slate-200'
);
$priorityClasses = array(
    'LOW' => 'text-slate-500',
    'NORMAL' => 'text-blue-600 dark:text-blue-300',
    'HIGH' => 'text-red-600 dark:text-red-300'
);

include __DIR__ . '/../includes/header.php';
?>

<div class="space-y-6">
    <div class="flex items-start justify-between gap-4">
        <div>
            <h1 class="text-2xl font-bold">Todo İşler</h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">Küçük işleri oluşturun, atayın ve takip edin.</p>
        </div>
        <button type="button" id="toggleTodoForm" class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm hover:bg-blue-700">+ Yeni Görev</button>
    </div>

    <div class="flex flex-wrap items-center gap-2 mb-2">
        <a href="<?php echo APP_URL; ?>pages/todos.php?filter=my"
           class="px-4 py-2 rounded-lg text-sm <?php echo $filter === 'my' ? 'bg-blue-600 text-white' : 'bg-gray-100 dark:bg-gray-800 text-gray-700 dark:text-gray-300 hover:bg-gray-200 dark:hover:bg-gray-700'; ?>">
            👤 Benim İşlerim
        </a>
        <a href="<?php echo APP_URL; ?>pages/todos.php?filter=all"
           class="px-4 py-2 rounded-lg text-sm <?php echo $filter === 'all' ? 'bg-blue-600 text-white' : 'bg-gray-100 dark:bg-gray-800 text-gray-700 dark:text-gray-300 hover:bg-gray-200 dark:hover:bg-gray-700'; ?>">
            🌐 Tüm İşler
        </a>
        <select onchange="if(this.value) { var base='<?php echo APP_URL; ?>pages/todos.php'; window.location = base + '?filter=user&user_id=' + encodeURIComponent(this.value); }"
                class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg text-sm bg-white dark:bg-gray-800 text-gray-700 dark:text-gray-300">
            <option value="">👥 Kullanıcıya göre...</option>
            <?php foreach ($users as $user): ?>
            <option value="<?php echo $user['id']; ?>" <?php echo ($filter === 'user' && $filterUserId === $user['id']) ? 'selected' : ''; ?>><?php echo escapeHtml($user['name']); ?></option>
            <?php endforeach; ?>
        </select>
    </div>

    <form id="todoForm" method="POST" action="<?php echo APP_URL; ?>api/todos.php" class="hidden bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <input type="hidden" name="action" value="create">
        <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div class="md:col-span-2">
                <label class="block text-sm font-medium mb-1">Görev başlığı</label>
                <input type="text" name="title" required class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700" placeholder="Örn. Servis loglarını kontrol et">
            </div>
            <div class="md:col-span-2">
                <label class="block text-sm font-medium mb-1">Açıklama</label>
                <textarea name="description" rows="2" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 resize-none" placeholder="İşle ilgili kısa not"></textarea>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Kime atanacak?</label>
                <select name="assigned_to" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
                    <option value="<?php echo $currentUser['id']; ?>">Kendim</option>
                    <?php foreach ($users as $user): if ($user['id'] === $currentUser['id']) continue; ?>
                    <option value="<?php echo $user['id']; ?>"><?php echo escapeHtml($user['name']); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Üst görev</label>
                <select name="parent_id" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
                    <option value="">Ana görev</option>
                    <?php foreach ($roots as $root): if (in_array($root['status'], array('DONE', 'CANCELLED'), true)) continue; ?>
                    <option value="<?php echo $root['id']; ?>">Alt görev: <?php echo escapeHtml($root['title']); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Öncelik</label>
                <select name="priority" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
                    <option value="NORMAL">Normal</option>
                    <option value="HIGH">Yüksek</option>
                    <option value="LOW">Düşük</option>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Son tarih</label>
                <input type="date" name="due_date" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
            </div>
        </div>
        <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm hover:bg-blue-700">Görevi Oluştur</button>
    </form>

    <?php if (empty($roots)): ?>
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-8 text-center text-sm text-gray-500 dark:text-gray-400">Henüz görev bulunmuyor.</div>
    <?php else: ?>
    <div class="space-y-3">
        <?php foreach ($roots as $todo):
            $canEdit = $isAdmin || $todo['creator_id'] === $currentUser['id'] || $todo['assigned_to'] === $currentUser['id'];
            $todoClosed = in_array($todo['status'], array('DONE', 'CANCELLED'), true);
        ?>
        <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4 <?php echo $todoClosed ? 'opacity-70' : ''; ?>" id="todo_<?php echo $todo['id']; ?>">
            <div class="flex items-start justify-between gap-3">
                <div class="min-w-0">
                    <div class="flex flex-wrap items-center gap-2">
                        <h2 class="font-semibold <?php echo $todoClosed ? 'line-through' : ''; ?>"><?php echo escapeHtml($todo['title']); ?></h2>
                        <span class="text-xs px-2 py-0.5 rounded-full <?php echo $statusClasses[$todo['status']]; ?>"><?php echo $statusLabels[$todo['status']]; ?></span>
                        <span class="text-xs font-medium <?php echo $priorityClasses[$todo['priority']]; ?>">● <?php echo $priorityLabels[$todo['priority']]; ?></span>
                    </div>
                    <?php if ($todo['description']): ?><p class="text-sm text-gray-600 dark:text-gray-300 mt-2 whitespace-pre-wrap"><?php echo escapeHtml($todo['description']); ?></p><?php endif; ?>
                    <p class="text-xs text-gray-500 dark:text-gray-400 mt-2">Atanan: <?php echo escapeHtml($todo['assignee_name']); ?> · Oluşturan: <?php echo escapeHtml($todo['creator_name']); ?><?php if ($todo['due_date']): ?> · Son tarih: <?php echo escapeHtml(formatDateShort($todo['due_date'])); ?><?php endif; ?></p>
                </div>
                <div class="flex flex-wrap justify-end gap-1 shrink-0">
                    <?php if ($canEdit): ?>
                    <?php if (!$todoClosed && $todo['assigned_to'] !== $currentUser['id']): ?>
                    <form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="claim"><input type="hidden" name="todo_id" value="<?php echo $todo['id']; ?>"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="px-2 py-1 text-xs bg-amber-100 text-amber-700 rounded hover:bg-amber-200 dark:bg-amber-900/30 dark:text-amber-300">Üzerime Al</button></form>
                    <?php endif; ?>
                    <?php if (!$todoClosed): ?>
                    <?php if ($todo['status'] === 'TODO'): ?><form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="update"><input type="hidden" name="todo_id" value="<?php echo $todo['id']; ?>"><input type="hidden" name="status" value="IN_PROGRESS"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="px-2 py-1 text-xs bg-blue-100 text-blue-700 rounded hover:bg-blue-200 dark:bg-blue-900/30 dark:text-blue-300">Başlat</button></form><?php endif; ?>
                    <form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="update"><input type="hidden" name="todo_id" value="<?php echo $todo['id']; ?>"><input type="hidden" name="status" value="DONE"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="px-2 py-1 text-xs bg-emerald-100 text-emerald-700 rounded hover:bg-emerald-200 dark:bg-emerald-900/30 dark:text-emerald-300">Tamamla</button></form>
                    <form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="cancel"><input type="hidden" name="todo_id" value="<?php echo $todo['id']; ?>"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="px-2 py-1 text-xs bg-slate-100 text-slate-700 rounded hover:bg-slate-200 dark:bg-slate-700 dark:text-slate-200">İptal Et</button></form>
                    <?php elseif ($todo['status'] === 'CANCELLED'): ?>
                    <form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="reopen"><input type="hidden" name="todo_id" value="<?php echo $todo['id']; ?>"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="px-2 py-1 text-xs bg-blue-100 text-blue-700 rounded hover:bg-blue-200 dark:bg-blue-900/30 dark:text-blue-300">Yeniden Aç</button></form>
                    <?php endif; ?>
                    <button onclick="editTodo('<?php echo $todo['id']; ?>')" class="px-2 py-1 text-xs bg-gray-100 text-gray-700 rounded hover:bg-gray-200 dark:bg-gray-800 dark:text-gray-400">Düzenle</button>
                    <?php endif; ?>
                </div>
            </div>

            <?php if (!empty($children[$todo['id']])): ?>
            <div class="mt-4 ml-4 pl-4 border-l-2 border-blue-200 dark:border-blue-800 space-y-2">
                <?php foreach ($children[$todo['id']] as $child):
                    $canEditChild = $isAdmin || $child['creator_id'] === $currentUser['id'] || $child['assigned_to'] === $currentUser['id'];
                    $childClosed = in_array($child['status'], array('DONE', 'CANCELLED'), true);
                ?>
                <div class="rounded-lg bg-gray-50 dark:bg-gray-700/50 p-3 <?php echo $childClosed ? 'opacity-70' : ''; ?>">
                    <div class="flex items-center justify-between gap-2">
                        <div class="flex items-center gap-2 min-w-0">
                            <span class="text-sm <?php echo $childClosed ? 'line-through' : ''; ?>"><?php echo escapeHtml($child['title']); ?></span>
                            <span class="text-xs px-2 py-0.5 rounded-full <?php echo $statusClasses[$child['status']]; ?>"><?php echo $statusLabels[$child['status']]; ?></span>
                        </div>
                        <div class="flex gap-1 shrink-0">
                            <?php if ($canEditChild): ?>
                            <?php if (!$childClosed && $child['assigned_to'] !== $currentUser['id']): ?><form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="claim"><input type="hidden" name="todo_id" value="<?php echo $child['id']; ?>"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="text-xs text-amber-700 dark:text-amber-300">Üzerime Al</button></form><?php endif; ?>
                            <?php if (!$childClosed): ?><?php if ($child['status'] === 'TODO'): ?><form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="update"><input type="hidden" name="todo_id" value="<?php echo $child['id']; ?>"><input type="hidden" name="status" value="IN_PROGRESS"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="text-xs text-blue-700 dark:text-blue-300">Başlat</button></form><?php endif; ?><form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="update"><input type="hidden" name="todo_id" value="<?php echo $child['id']; ?>"><input type="hidden" name="status" value="DONE"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="text-xs text-emerald-700 dark:text-emerald-300">Tamamla</button></form><form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="cancel"><input type="hidden" name="todo_id" value="<?php echo $child['id']; ?>"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="text-xs text-slate-600 dark:text-slate-300">İptal Et</button></form><?php endif; ?>
                            <?php if ($child['status'] === 'CANCELLED'): ?><form class="todo-action-form" method="POST" action="<?php echo APP_URL; ?>api/todos.php"><input type="hidden" name="action" value="reopen"><input type="hidden" name="todo_id" value="<?php echo $child['id']; ?>"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button class="text-xs text-blue-700 dark:text-blue-300">Yeniden Aç</button></form><?php endif; ?>
                            <button onclick="editTodo('<?php echo $child['id']; ?>')" class="text-xs text-gray-500 hover:text-gray-700 dark:text-gray-400 dark:hover:text-gray-200">Düzenle</button>
                            <?php endif; ?>
                        </div>
                    </div>
                    <div class="text-xs text-gray-500 dark:text-gray-400 mt-1">Atanan: <?php echo escapeHtml($child['assignee_name']); ?></div>
                </div>
                <?php endforeach; ?>
            </div>
            <?php endif; ?>
        </div>
        <?php endforeach; ?>
    </div>
    <?php endif; ?>
</div>

<!-- Edit Modal -->
<div id="editModal" class="fixed inset-0 z-50 hidden bg-black bg-opacity-50 flex items-center justify-center" onclick="closeEditModal()">
    <div class="bg-white dark:bg-gray-800 rounded-xl p-6 max-w-lg w-full mx-4 shadow-xl" onclick="event.stopPropagation()">
        <h3 class="font-semibold text-lg mb-4">Görevi Düzenle</h3>
        <form id="editForm" class="space-y-4">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="todo_id" id="edit_todo_id">
            <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
            <div>
                <label class="block text-sm font-medium mb-1">Başlık</label>
                <input type="text" name="title" id="edit_title" required class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Açıklama</label>
                <textarea name="description" id="edit_description" rows="2" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 resize-none"></textarea>
            </div>
            <div class="grid grid-cols-2 gap-4">
                <div>
                    <label class="block text-sm font-medium mb-1">Atanan</label>
                    <select name="assigned_to" id="edit_assigned_to" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
                        <option value="">Seçin</option>
                        <?php foreach ($users as $user): ?>
                        <option value="<?php echo $user['id']; ?>"><?php echo escapeHtml($user['name']); ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div>
                    <label class="block text-sm font-medium mb-1">Durum</label>
                    <select name="status" id="edit_status" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
                        <option value="TODO">Bekliyor</option>
                        <option value="IN_PROGRESS">Devam Ediyor</option>
                        <option value="DONE">Tamamlandı</option>
                        <option value="CANCELLED">İptal Edildi</option>
                    </select>
                </div>
                <div>
                    <label class="block text-sm font-medium mb-1">Öncelik</label>
                    <select name="priority" id="edit_priority" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
                        <option value="LOW">Düşük</option>
                        <option value="NORMAL">Normal</option>
                        <option value="HIGH">Yüksek</option>
                    </select>
                </div>
                <div>
                    <label class="block text-sm font-medium mb-1">Son tarih</label>
                    <input type="date" name="due_date" id="edit_due_date" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
                </div>
            </div>
            <div class="flex gap-2 pt-2">
                <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm hover:bg-blue-700">Kaydet</button>
                <button type="button" onclick="closeEditModal()" class="px-4 py-2 bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300 rounded-lg text-sm hover:bg-gray-200 dark:hover:bg-gray-600">İptal</button>
            </div>
        </form>
    </div>
</div>

<script>
var todosData = <?php echo json_encode($filteredTodos); ?>;

document.getElementById('toggleTodoForm').addEventListener('click', function() {
    var form = document.getElementById('todoForm');
    form.classList.toggle('hidden');
    this.textContent = form.classList.contains('hidden') ? '+ Yeni Görev' : 'Formu Kapat';
});

document.querySelectorAll('.todo-action-form, #todoForm').forEach(function(form) {
    form.addEventListener('submit', function(e) {
        e.preventDefault();
        var actionInput = form.querySelector('input[name="action"]');
        if (actionInput && actionInput.value === 'cancel') {
            var reason = window.prompt('İptal nedeni (opsiyonel):', '');
            if (reason === null) return;
            var reasonInput = form.querySelector('input[name="reason"]');
            if (!reasonInput) {
                reasonInput = document.createElement('input');
                reasonInput.type = 'hidden';
                reasonInput.name = 'reason';
                form.appendChild(reasonInput);
            }
            reasonInput.value = reason;
        }
        fetch(form.getAttribute('action'), { method: 'POST', body: new FormData(form) })
            .then(function(response) { return response.json(); })
            .then(function(data) {
                if (data.error) { alert(data.error); return; }
                window.location.reload();
            })
            .catch(function() { alert('İşlem gerçekleştirilemedi.'); });
    });
});

document.getElementById('editForm').addEventListener('submit', function(e) {
    e.preventDefault();
    fetch('<?php echo APP_URL; ?>api/todos.php', { method: 'POST', body: new FormData(this) })
        .then(function(response) { return response.json(); })
        .then(function(data) {
            if (data.error) { alert(data.error); return; }
            closeEditModal();
            window.location.reload();
        })
        .catch(function() { alert('Güncelleme başarısız'); });
});

function editTodo(todoId) {
    var todo = null;
    for (var i = 0; i < todosData.length; i++) {
        if (todosData[i].id === todoId) { todo = todosData[i]; break; }
    }
    if (!todo) { alert('Görev bulunamadı'); return; }

    document.getElementById('edit_todo_id').value = todo.id;
    document.getElementById('edit_title').value = todo.title;
    document.getElementById('edit_description').value = todo.description || '';
    document.getElementById('edit_assigned_to').value = todo.assigned_to || '';
    document.getElementById('edit_status').value = todo.status;
    document.getElementById('edit_priority').value = todo.priority;
    document.getElementById('edit_due_date').value = todo.due_date || '';
    document.getElementById('editModal').classList.remove('hidden');
}

function closeEditModal() {
    document.getElementById('editModal').classList.add('hidden');
}
</script>

<?php include __DIR__ . '/../includes/footer.php'; ?>
