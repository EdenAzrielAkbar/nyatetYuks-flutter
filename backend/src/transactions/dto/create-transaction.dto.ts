import {
  IsString,
  IsNotEmpty,
  IsOptional,
  IsUUID,
  IsDateString,
  Matches,
  MaxLength,
} from 'class-validator';

export class CreateTransactionDto {
  @IsUUID()
  categoryId: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(150)
  title: string;

  @IsString()
  @MaxLength(16)
  @Matches(/^(?=.*[1-9])\d{1,13}(\.\d{1,2})?$/, {
    message:
      'amount harus lebih dari 0, maksimal 13 digit sebelum desimal dan 2 digit desimal',
  })
  amount: string;

  @IsDateString()
  date: string;

  @IsOptional()
  @IsString()
  @MaxLength(5000)
  note?: string;
}
