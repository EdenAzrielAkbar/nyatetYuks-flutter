import { vi } from 'vitest';
import { PrismaService } from './prisma.service.js';

describe('PrismaService', () => {
  it('initializes the Prisma MariaDB adapter from environment configuration', () => {
    const values: Record<string, string> = {
      DB_HOST: '127.0.0.1',
      DB_PORT: '3309',
      DB_USER: 'root',
      DB_PASSWORD: 'test-password',
      DB_NAME: 'nyatetyukzs_test',
    };
    const configService = {
      getOrThrow: vi.fn((key: string) => values[key]),
    };

    const service = new PrismaService(configService as any);

    expect(service).toBeDefined();
    expect(configService.getOrThrow).toHaveBeenCalledWith('DB_HOST');
    expect(configService.getOrThrow).toHaveBeenCalledWith('DB_PORT');
    expect(configService.getOrThrow).toHaveBeenCalledWith('DB_USER');
    expect(configService.getOrThrow).toHaveBeenCalledWith('DB_PASSWORD');
    expect(configService.getOrThrow).toHaveBeenCalledWith('DB_NAME');
  });
});
