<?php
class Admin_Model_Resource_Role extends Core_Model_Resource_Abstract{
    public function _construct(){
        $this->init("admin_role","role_id");
       }
}
?>