import { vi } from 'vitest';
import { TransactionsController } from './transactions.controller.js';

describe('TransactionsController', () => {
  it('passes the authenticated user ID to the transaction service', async () => {
    const transactionsService = {
      findAll: vi.fn().mockResolvedValue([{ id: 'transaction-1' }]),
    };
    const controller = new TransactionsController(transactionsService as any);
    const request = { user: { userId: 'user-1', username: 'test' } };

    await expect(controller.findAll(request as any)).resolves.toEqual([
      { id: 'transaction-1' },
    ]);
    expect(transactionsService.findAll).toHaveBeenCalledWith('user-1');
  });
});
