<?php
class Admin_Block_Widget_Grid_Columns_Edit extends Admin_Block_Widget_Grid_Columns_Abstract {
    public function render() {
        $callback = $this->_data['callback'];
        return '<a class="nv-btn nv-btn-sm nv-btn-ghost" href="' . $this->getlink()->$callback($this->_row) . '"><i class="fa-solid fa-pen"></i> ' . ucfirst($this->_data['lable']) . '</a>';
    }
}
?>
