import { vi } from 'vitest';
import { AuthController } from './auth.controller.js';

describe('AuthController', () => {
  it('forwards registration and login requests to AuthService', async () => {
    const authService = {
      register: vi.fn().mockResolvedValue({ message: 'Registrasi berhasil' }),
      login: vi.fn().mockResolvedValue({ accessToken: 'token' }),
    };
    const controller = new AuthController(authService as any);
    const registerDto = { fullName: 'Test User', username: 'test', password: 'password123' };
    const loginDto = { username: 'test', password: 'password123' };

    await expect(controller.register(registerDto)).resolves.toEqual({
      message: 'Registrasi berhasil',
    });
    await expect(controller.login(loginDto)).resolves.toEqual({
      accessToken: 'token',
    });
    expect(authService.register).toHaveBeenCalledWith(registerDto);
    expect(authService.login).toHaveBeenCalledWith(loginDto);
  });
});
