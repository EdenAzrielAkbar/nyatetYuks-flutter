import { NotFoundException } from '@nestjs/common';
import { vi } from 'vitest';
import { TransactionsService } from './transactions.service.js';

describe('TransactionsService', () => {
  const prisma = {
    category: { findFirst: vi.fn() },
    transaction: {
      create: vi.fn(),
      findMany: vi.fn(),
      findFirst: vi.fn(),
      update: vi.fn(),
      delete: vi.fn(),
    },
  };
  let service: TransactionsService;

  beforeEach(() => {
    vi.clearAllMocks();
    service = new TransactionsService(prisma as any);
  });

  it('creates a transaction only when its category belongs to the user', async () => {
    const dto = {
      categoryId: 'category-1',
      title: 'Makan siang',
      amount: '25000',
      date: '2026-12-08',
      note: 'Catatan',
    };
    const saved = { id: 'transaction-1', ...dto };
    prisma.category.findFirst.mockResolvedValue({ id: 'category-1', userId: 'user-1' });
    prisma.transaction.create.mockResolvedValue(saved);

    await expect(service.create('user-1', dto)).resolves.toEqual(saved);
    expect(prisma.category.findFirst).toHaveBeenCalledWith({
      where: { id: 'category-1', userId: 'user-1' },
    });
    expect(prisma.transaction.create).toHaveBeenCalled();
  });

  it('rejects a category that does not belong to the user', async () => {
    prisma.category.findFirst.mockResolvedValue(null);

    await expect(
      service.create('user-1', {
        categoryId: 'foreign-category',
        title: 'Makan',
        amount: '25000',
        date: '2026-12-08',
      }),
    ).rejects.toBeInstanceOf(NotFoundException);
    expect(prisma.transaction.create).not.toHaveBeenCalled();
  });

  it('filters transaction history through the owner of its category', async () => {
    prisma.transaction.findMany.mockResolvedValue([]);

    await expect(service.findAll('user-1')).resolves.toEqual([]);
    expect(prisma.transaction.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { category: { userId: 'user-1' } },
        orderBy: { date: 'desc' },
      }),
    );
  });

  it('does not update a transaction owned by another user', async () => {
    prisma.transaction.findFirst.mockResolvedValue(null);

    await expect(
      service.update('transaction-1', 'user-1', { title: 'Updated' }),
    ).rejects.toBeInstanceOf(NotFoundException);
    expect(prisma.transaction.update).not.toHaveBeenCalled();
  });
});
