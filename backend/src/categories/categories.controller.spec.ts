import { vi } from 'vitest';
import { CategoriesController } from './categories.controller.js';

describe('CategoriesController', () => {
  it('passes the authenticated user ID to the category service', async () => {
    const categoriesService = {
      findAll: vi.fn().mockResolvedValue([{ id: 'category-1' }]),
    };
    const controller = new CategoriesController(categoriesService as any);
    const request = { user: { userId: 'user-1', username: 'test' } };

    await expect(controller.findAll(request as any)).resolves.toEqual([
      { id: 'category-1' },
    ]);
    expect(categoriesService.findAll).toHaveBeenCalledWith('user-1');
  });
});
