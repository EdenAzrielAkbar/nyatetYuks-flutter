import { NotFoundException } from '@nestjs/common';
import { vi } from 'vitest';
import { UsersService } from './users.service.js';

describe('UsersService', () => {
  const prisma = { user: { findUnique: vi.fn() } };
  let service: UsersService;

  beforeEach(() => {
    vi.clearAllMocks();
    service = new UsersService(prisma as any);
  });

  it('returns a safe user profile without password data', async () => {
    const user = { id: 'user-1', fullName: 'Test User', username: 'test' };
    prisma.user.findUnique.mockResolvedValue(user);

    await expect(service.findOne('user-1')).resolves.toEqual(user);
    expect(prisma.user.findUnique).toHaveBeenCalledWith({
      where: { id: 'user-1' },
      select: {
        id: true,
        fullName: true,
        username: true,
        createdAt: true,
      },
    });
  });

  it('throws NotFoundException for an unknown user', async () => {
    prisma.user.findUnique.mockResolvedValue(null);

    await expect(service.findOne('missing')).rejects.toBeInstanceOf(NotFoundException);
  });
});
