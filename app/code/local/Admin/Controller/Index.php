<?php

Class Admin_Controller_Index extends Core_Controller_Admin_Action{
    public function IndexAction(){
        $this->redirect('admin/dashboard/list');
    }   
}
?>