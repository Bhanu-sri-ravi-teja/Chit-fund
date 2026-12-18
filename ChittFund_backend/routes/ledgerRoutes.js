const router = require('express').Router();
const c = require('../controllers/ledgerController');

router.get('/members/all', c.getMembers);
router.get('/:month', c.getLedger);
router.post('/pay', c.recordPayment);
router.post('/month', c.saveMonth);
router.put('/pay', c.updatePayment);

module.exports = router;