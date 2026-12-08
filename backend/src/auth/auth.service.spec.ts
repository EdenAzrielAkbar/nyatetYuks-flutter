import { UnauthorizedException } from '@nestjs/common';
import { vi } from 'vitest';
import { AuthService } from './auth.service.js';

describe('AuthService', () => {
  const prisma = { user: { findUnique: vi.fn() } };
  const usersService = { create: vi.fn() };
  const jwtService = { signAsync: vi.fn() };
  let service: AuthService;

  beforeEach(() => {
    vi.clearAllMocks();
    service = new AuthService(prisma as any, usersService as any, jwtService as any);
  });

  it('delegates registration to UsersService', async () => {
    const dto = { fullName: 'Test User', username: 'test', password: 'password123' };
    usersService.create.mockResolvedValue({ id: 'user-1', username: 'test' });

    await expect(service.register(dto)).resolves.toEqual({
      message: 'Registrasi berhasil',
      user: { id: 'user-1', username: 'test' },
    });
    expect(usersService.create).toHaveBeenCalledWith(dto);
  });

  it('rejects login when the username does not exist', async () => {
    prisma.user.findUnique.mockResolvedValue(null);

    await expect(
      service.login({ username: 'missing', password: 'password123' }),
    ).rejects.toBeInstanceOf(UnauthorizedException);
    expect(jwtService.signAsync).not.toHaveBeenCalled();
  });
});
