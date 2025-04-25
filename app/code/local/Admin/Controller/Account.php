<?php
class Admin_Controller_Account extends Core_Controller_Admin_Action
{
    protected $_allowedActions = [
        'login',
        'loginPost',
        'logout'
    ];
    public function loginAction()
    {
        
        $layout = $this->getLayout();
        $view = $layout->createBlock('Admin/Account_Login')
            ->setTemplate('admin/account/login.phtml');
            $layout->getChild('content')
                ->addchild('login', $view);
            $layout->toHtml();
    }
    public function loginPostAction()
    {
        $session = Mage::getSingleton('core/session');
        $params = $this->getRequest()->getParam('admin_user');
        $username = isset($params['username']) ? trim((string)$params['username']) : '';
        $password = isset($params['password_hash']) ? (string)$params['password_hash'] : '';

        if ($username === '' || $password === '') {
            Mage::getSingleton('core/message')->addMessage('error', 'Please enter both username and password.');
            $this->redirect('admin/account/login');
        }

        $adminUser = Mage::getModel('admin/user');
        $adminData = $adminUser->load($username, "username");
        if ($adminData->getAdminId() && $username === $adminData->getUsername() && $password === $adminData->getPasswordHash())
        {
           $session->set('login', $adminData->getAdminId());
           $session->set('id', $adminData->getAdminId());
           $this->redirect("admin/dashboard/list");
        }
        else{
            $session->remove("login");
            $session->remove('id');
            Mage::getSingleton('core/message')->addMessage('error', 'Invalid admin username or password.');
            $this->redirect('admin/account/login');
        }
    }
 
    public function logoutAction(){
        $sessionModel = Mage::getSingleton('core/session');
        $sessionModel->remove("login");
        $sessionModel->remove("id");
        $this->redirect('admin/account/login');
    }
}
