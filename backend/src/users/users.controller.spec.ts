import { vi } from 'vitest';
import { UsersController } from './users.controller.js';

describe('UsersController', () => {
  it('returns the profile belonging to the authenticated user', async () => {
    const usersService = {
      findOne: vi.fn().mockResolvedValue({ id: 'user-1', username: 'test' }),
    };
    const controller = new UsersController(usersService as any);
    const request = { user: { userId: 'user-1', username: 'test' } };

    await expect(controller.findMe(request as any)).resolves.toEqual({
      id: 'user-1',
      username: 'test',
    });
    expect(usersService.findOne).toHaveBeenCalledWith('user-1');
  });
});
