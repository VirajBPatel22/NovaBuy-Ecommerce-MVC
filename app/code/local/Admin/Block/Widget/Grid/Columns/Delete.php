<?php
class Admin_Block_Widget_Grid_Columns_Delete extends Admin_Block_Widget_Grid_Columns_Abstract {
    public function render() {
        $callback = $this->_data['callback'];
        return '<a class="nv-btn nv-btn-sm nv-btn-danger-ghost" href="' . $this->getlink()->$callback($this->_row) . '" onclick="return confirm(\'Are you sure you want to delete this item?\');"><i class="fa-regular fa-trash-can"></i> ' . ucfirst($this->_data['lable']) . '</a>';
    }
}
?>
