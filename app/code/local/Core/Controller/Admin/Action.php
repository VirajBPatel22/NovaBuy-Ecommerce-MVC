<?php
class Core_Controller_Admin_Action extends Core_Controller_Front_Action{
    protected $_allowedActions =[];
    protected $_roleAllowedAction = ['dashboard','event','replay'];
    public function __construct()
    {
        $this->_init();
    }
    protected function _init(){
        $isLogin = $this->getSession()
        ->get('login');
        $id = $this->getSession()->get('id');
        $actionName = strtolower((string)$this->getRequest()->getActionName());
        $allowedActions = array_map('strtolower', $this->_allowedActions);

        if (!in_array($actionName, $allowedActions)) {
            if ($isLogin === $id && !empty($isLogin)) {
                $adminId = Mage::getSingleton('admin/user')->load($id);
                if (!$adminId->getAdminId()) {
                    $this->redirect("admin/account/login");
                }

                $roleId = Mage::getSingleton('admin/role')->load($adminId->getRoleId());
                $decoded = $roleId->getPermissions() ? json_decode($roleId->getPermissions(), true) : [];
                $json = isset($decoded['menu']) && is_array($decoded['menu']) ? $decoded['menu'] : [];
                foreach ($json as $value) {
                    $this->_roleAllowedAction[] = strtolower((string)$value);
                }
                $controller = $this->getRequest()->getControllerName();
                $controllername = explode('_', (string)$controller);
                if (!in_array(strtolower($controllername[0]), $this->_roleAllowedAction)) {
                    $this->redirect("admin/account/login");
                }
            } else {
                $this->redirect("admin/account/login");
            }
        }
    }



    public function getLayout(){
        return Mage::getBlockSingleton('core/Admin_Layout');
    }
}

?>
