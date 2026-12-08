import { vi } from 'vitest';
import { CategoriesService } from './categories.service.js';

describe('CategoriesService', () => {
  const prisma = {
    user: { findUnique: vi.fn() },
    category: {
      findFirst: vi.fn(),
      findMany: vi.fn(),
      create: vi.fn(),
      update: vi.fn(),
      delete: vi.fn(),
    },
  };
  let service: CategoriesService;

  beforeEach(() => {
    vi.clearAllMocks();
    service = new CategoriesService(prisma as any);
  });

  it('returns only categories belonging to the authenticated user', async () => {
    const categories = [{ id: 'category-1', userId: 'user-1', name: 'Makan' }];
    prisma.category.findMany.mockResolvedValue(categories);

    await expect(service.findAll('user-1')).resolves.toEqual(categories);
    expect(prisma.category.findMany).toHaveBeenCalledWith({
      where: { userId: 'user-1' },
      orderBy: { createdAt: 'desc' },
    });
  });

  it('checks category ownership before returning a category', async () => {
    const category = { id: 'category-1', userId: 'user-1' };
    prisma.category.findFirst.mockResolvedValue(category);

    await expect(service.findOne('category-1', 'user-1')).resolves.toEqual(category);
    expect(prisma.category.findFirst).toHaveBeenCalledWith({
      where: { id: 'category-1', userId: 'user-1' },
    });
  });
});
